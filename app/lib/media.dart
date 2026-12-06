import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'dart:ui' as ui;

import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb, listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:video_player/video_player.dart';

import 'browser.dart' if (dart.library.js_interop) 'browser_web.dart' as browser;
import 'app_lock.dart' show secureWhile;
import 'format.dart' show asInt;
import 'links.dart' show appChannel, isAndroid;
import 'location.dart';
import 'l10n/app_localizations.dart';
import 'onboarding.dart' show showError, toast;
import 'src/rust/api/core.dart';

/// What stands in for a message in the chat list, quotes and notifications.
String messageText(AppLocalizations t, MessageView m) {
  final a = m.attachment;
  if (a == null) {
    if (locationOf(m.text) == null) return m.text;
    return '📍 ${liveUntil(m.text) == null ? t.location : t.liveLocation}';
  }
  if (a.voiceNote) return '🎤 ${t.voiceMessage} (${formatDuration(a.durationMs)})';
  if (a.sticker) return '💟 ${t.sticker}';
  if (a.viewOnce) return '📷 ${t.viewOncePhoto}';
  return switch (kindOf(a)) {
    AttachmentKind.audio => '🎵 ${a.fileName}',
    AttachmentKind.image => '📷 ${t.photo}',
    AttachmentKind.video => '🎥 ${t.video} (${formatDuration(a.durationMs)})',
    AttachmentKind.file => '📄 ${a.fileName}',
  };
}

/// Android: the screen stays on (recording, a playing video): a lock would cut it off. The
/// browser keeps it on by itself while a video plays.
Future<void> keepScreenOn(bool on) async {
  if (!isAndroid) return;
  try {
    await const MethodChannel('siegel/window').invokeMethod<void>('keepOn', on);
  } on PlatformException {
    // it goes on regardless
  }
}

String formatDuration(int ms) {
  final s = (ms / 1000).round();
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

/// MED-09: 64 bars from loudness samples in dBFS (-60 dB and quieter is silence), 0-255 each.
Uint8List waveform(List<double> dbfs, [int bars = 64]) {
  if (dbfs.isEmpty) return Uint8List(0);
  final out = Uint8List(min(bars, dbfs.length));
  for (var i = 0; i < out.length; i++) {
    final slice = dbfs.sublist(i * dbfs.length ~/ out.length, (i + 1) * dbfs.length ~/ out.length);
    final loudest = slice.reduce(max);
    out[i] = (((loudest + 60) / 60).clamp(0.0, 1.0) * 255).round();
  }
  return out;
}

/// Phones: the recording is the file at [path] ([data] empty), the caller's to delete.
typedef Recording = ({Uint8List data, String path, int ms, Uint8List waveform});

/// MED-09: AAC-LC in M4A from the platform encoder. The recording sits in the app's cache only
/// until it is sent or cancelled.
class VoiceRecorder {
  final _rec = AudioRecorder();
  Directory? _dir;
  final _levels = <double>[];
  final _watch = Stopwatch();
  StreamSubscription<Amplitude>? _sub;

  Duration get elapsed => _watch.elapsed;

  /// The microphone is recording (start can take a moment).
  bool get live => _watch.isRunning;

  /// What the recording is: AAC in M4A, or in a browser without AAC recording, Opus in WebM.
  String mime = 'audio/mp4';

  /// False when the microphone permission was refused.
  Future<bool> start() async {
    if (!await _rec.hasPermission()) return false;
    unawaited(keepScreenOn(true));
    if (kIsWeb) {
      // The browser keeps it in memory; stop() hands back a blob: URL (M8 part 6).
      final aac = await _rec.isEncoderSupported(AudioEncoder.aacLc);
      mime = aac ? 'audio/mp4' : 'audio/webm';
      await _rec.start(RecordConfig(encoder: aac ? AudioEncoder.aacLc : AudioEncoder.opus), path: '');
    } else {
      final dir = _dir ??= await getTemporaryDirectory();
      await _rec.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: '${dir.path}/voice-${DateTime.now().microsecondsSinceEpoch}.m4a',
      );
    }
    _sub = _rec.onAmplitudeChanged(const Duration(milliseconds: 100)).listen((a) => _levels.add(a.current));
    _watch
      ..reset()
      ..start();
    return true;
  }

  /// Ends the recording; null (and its file deleted) when [keep] is false.
  Future<Recording?> stop({bool keep = true}) async {
    _watch.stop();
    unawaited(keepScreenOn(false));
    await _sub?.cancel();
    final path = await _rec.stop();
    if (path == null) return null;
    if (kIsWeb) {
      try {
        return keep
            ? (
                data: await browser.fetchBytes(path),
                path: '',
                ms: _watch.elapsedMilliseconds,
                waveform: waveform(_levels),
              )
            : null;
      } finally {
        _levels.clear();
        browser.revokeUrl(path);
      }
    }
    // Sent from the file, like a video: saved before it uploads, so a dropped upload resumes.
    final rec = (data: Uint8List(0), path: path, ms: _watch.elapsedMilliseconds, waveform: waveform(_levels));
    _levels.clear();
    if (!keep) File(path).delete().ignore();
    return keep ? rec : null;
  }

  void dispose() {
    unawaited(keepScreenOn(false));
    unawaited(_rec.dispose());
  }
}

/// A voice note or audio file in a bubble: downloads on first play (MED-12: audio is manual),
/// plays from memory, one at a time.
class AudioMessage extends StatefulWidget {
  const AudioMessage({super.key, required this.core, required this.message});

  final Core core;
  final MessageView message;

  @override
  State<AudioMessage> createState() => _AudioMessageState();
}

class _AudioMessageState extends State<AudioMessage> {
  static const _waveWidth = 176.0; // the bubble's width less the play button
  static _AudioMessageState? _playing;
  AudioPlayer? _player;
  Uint8List? _data;
  bool _loading = false;
  Duration _pos = Duration.zero;
  Duration? _len;
  bool _scrubbing = false; // the finger, not the player, moves _pos

  AttachmentView get _a => widget.message.attachment!;
  bool get _isPlaying => _player?.state == PlayerState.playing;

  @override
  void dispose() {
    if (_playing == this) _playing = null;
    unawaited(_player?.dispose());
    super.dispose();
  }

  AudioPlayer _ensurePlayer() => _player ??= AudioPlayer()
    ..onPositionChanged.listen((p) => mounted && !_scrubbing ? setState(() => _pos = p) : null)
    ..onDurationChanged.listen((d) => mounted ? setState(() => _len = d) : null)
    ..onPlayerStateChanged.listen((_) => mounted ? setState(() {}) : null)
    ..onPlayerComplete.listen((_) => mounted ? setState(() => _pos = Duration.zero) : null);

  Future<void> _toggle() async {
    if (_isPlaying) return _player!.pause();
    if (_data == null) {
      setState(() => _loading = true);
      try {
        _data = await widget.core.attachmentData(messageId: widget.message.messageId);
      } on CoreError catch (e) {
        if (mounted) showError(context, e);
        return;
      } finally {
        if (mounted) setState(() => _loading = false);
      }
    }
    if (_playing != this) await _playing?._player?.pause();
    _playing = this;
    final p = _ensurePlayer();
    if (p.state == PlayerState.paused) return p.resume();
    await p.play(BytesSource(_data!, mimeType: _a.mimeType), position: _pos);
  }

  /// A tap or drag along the waveform. Before playing, it's where playing starts.
  void _scrub(double dx) {
    final total = _len ?? Duration(milliseconds: _a.durationMs);
    setState(() {
      _scrubbing = true;
      _pos = total * (dx / _waveWidth).clamp(0.0, 1.0);
    });
  }

  Future<void> _seek() async {
    _scrubbing = false;
    if (_player?.source != null) await _player!.seek(_pos);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final total = _len?.inMilliseconds ?? _a.durationMs;
    final progress = total > 0 ? (_pos.inMilliseconds / total).clamp(0.0, 1.0) : 0.0;
    return SizedBox(
      width: 240,
      child: Row(
        children: [
          _loading
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
                )
              : IconButton(
                  tooltip: _isPlaying ? t.pause : t.play,
                  icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                  onPressed: _toggle,
                ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!_a.voiceNote) Text(_a.fileName, maxLines: 1, overflow: TextOverflow.ellipsis),
                GestureDetector(
                  excludeFromSemantics: true, // seeking by touch; Play and Pause are the accessible controls
                  onTapDown: (d) => _scrub(d.localPosition.dx),
                  onTapUp: (_) => _seek(),
                  onTapCancel: _seek,
                  onHorizontalDragStart: (d) => _scrub(d.localPosition.dx),
                  onHorizontalDragUpdate: (d) => _scrub(d.localPosition.dx),
                  onHorizontalDragEnd: (_) => _seek(),
                  onHorizontalDragCancel: _seek,
                  child: _a.waveform.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: SizedBox(
                            width: _waveWidth,
                            child: LinearProgressIndicator(value: progress),
                          ),
                        )
                      : CustomPaint(
                          size: const Size(_waveWidth, 28),
                          painter: _WaveformPainter(_a.waveform, progress, colors.primary, colors.outline),
                        ),
                ),
                Text(
                  formatDuration(_isPlaying || _pos > Duration.zero ? _pos.inMilliseconds : total),
                  style: Theme.of(context).textTheme.labelSmall,
                  // CMP-05: "Voice message, 0:04", not just a time.
                  semanticsLabel: _a.voiceNote ? '${t.voiceMessage}, ${formatDuration(total)}' : formatDuration(total),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  _WaveformPainter(this.bars, this.progress, this.played, this.rest);

  final Uint8List bars;
  final double progress;
  final Color played, rest;

  @override
  void paint(Canvas canvas, Size size) {
    final step = size.width / bars.length;
    final paint = Paint()
      ..strokeWidth = max(1.5, step * 0.6)
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < bars.length; i++) {
      final h = max(2.0, bars[i] / 255 * size.height);
      final x = step * (i + 0.5);
      paint.color = (i + 0.5) / bars.length <= progress ? played : rest;
      canvas.drawLine(Offset(x, (size.height - h) / 2), Offset(x, (size.height + h) / 2), paint);
    }
  }

  @override
  bool shouldRepaint(_WaveformPainter old) => old.progress != progress || old.bars != bars;
}

/// Something picked to send, ready for Core.sendAttachment.
typedef Outgoing = ({
  Uint8List data,
  String mime,
  String name,
  int ms,
  int width,
  int height,
  Uint8List thumbnail,
  bool voice,
  Uint8List waveform,
  bool sticker,
  bool viewOnce,
  // Phones: a big file sent from disk instead of [data] (empty then); [temp] once sent, delete it.
  // The browser: a big one's blob: URL, read a piece at a time as it goes ([size] bytes).
  String path,
  bool temp,
  int size,
});

Outgoing outgoing(
  Uint8List data,
  String mime, {
  String name = '',
  int ms = 0,
  int width = 0,
  int height = 0,
  Uint8List? thumbnail,
  bool voice = false,
  Uint8List? waveform,
  bool sticker = false,
  bool viewOnce = false,
  String path = '',
  bool temp = false,
  int size = 0,
}) => (
  data: data,
  mime: mime,
  name: name,
  ms: ms,
  width: width,
  height: height,
  thumbnail: thumbnail ?? Uint8List(0),
  voice: voice,
  waveform: waveform ?? Uint8List(0),
  sticker: sticker,
  viewOnce: viewOnce,
  path: path,
  temp: temp,
  size: size,
);

/// MED-06: what goes in memory (photos, voice) …
const maxAttachment = 100 << 20;

/// … and what's sent from disk (videos and files; in the browser, a piece at a time).
const maxFile = 1 << 30;

class TooLarge implements Exception {}

/// The video couldn't be compressed, and the original is over 100 MB.
class CompressFailed implements Exception {}

const _mimes = {
  'mp3': 'audio/mpeg',
  'm4a': 'audio/mp4',
  'aac': 'audio/aac',
  'ogg': 'audio/ogg',
  'opus': 'audio/ogg',
  'wav': 'audio/wav',
  'flac': 'audio/flac',
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'png': 'image/png',
  'gif': 'image/gif',
  'webp': 'image/webp',
  'heic': 'image/heic',
  'mp4': 'video/mp4',
  'mov': 'video/quicktime',
  'pdf': 'application/pdf',
  'zip': 'application/zip',
  'txt': 'text/plain',
};

String mimeFor(String name) => _mimes[name.split('.').last.toLowerCase()] ?? 'application/octet-stream';

/// An image re-encoded without EXIF (so no location), scaled down so its shorter side is at
/// most [side]: JPEG, or WebP when [webp] and the device can write it. The bytes and their type.
/// A browser does it on a canvas; flutter_image_compress's web build would need a script we
/// don't load.
Future<(Uint8List, String)> reencode(
  Uint8List image, {
  int side = 1920,
  required int quality,
  bool webp = false,
}) async {
  final mime = webp ? 'image/webp' : 'image/jpeg';
  if (kIsWeb) return browser.compressImage(image, side, quality, mime);
  final out = await FlutterImageCompress.compressWithList(
    image,
    minWidth: side,
    minHeight: side,
    quality: quality,
    keepExif: false,
    format: webp ? CompressFormat.webp : CompressFormat.jpeg,
  );
  return (out, mime);
}

/// MED-04: a JPEG preview of at most 20 KB.
Future<Uint8List> thumbnailOf(Uint8List image) async {
  for (final (side, q) in [(160, 60), (120, 45), (80, 35)]) {
    final (t, _) = await reencode(image, side: side, quality: q);
    if (t.length <= 20 << 10) return t;
  }
  return Uint8List(0);
}

/// Decodes the first frame: a browser's ImageDescriptor can't say an image's size.
Future<(int, int)> sizeOf(Uint8List image) async {
  final c = await ui.instantiateImageCodec(image);
  final f = await c.getNextFrame();
  final s = (f.image.width, f.image.height);
  f.image.dispose();
  c.dispose();
  return s;
}

/// MED-07, MED-11: photos from the gallery, several at once, each compressed to at most 2048 px
/// as JPEG with no EXIF (so no location). GIFs go as they are, to stay animated.
Future<List<Outgoing>> pickPhotos() async => [
  for (final f in await ImagePicker().pickMultiImage(limit: maxPhotos))
    await photoOf(await f.readAsBytes(), gif: f.name.toLowerCase().endsWith('.gif')),
];

/// How many photos go in one pick, as on WhatsApp.
const maxPhotos = 30;

/// M9: a photo taken now, with the phone's camera. It lands in the app's cache, never in the
/// gallery, and the picker's copy is cleared once read.
Future<Outgoing?> takePhoto() => _photo(ImageSource.camera);

Future<Outgoing?> _photo(ImageSource source) async {
  final f = await ImagePicker().pickImage(source: source, preferredCameraDevice: CameraDevice.rear);
  if (f == null) return null;
  final raw = await f.readAsBytes();
  if (source == ImageSource.camera && !kIsWeb) File(f.path).delete().ignore(); // the plaintext copy
  return photoOf(raw, gif: f.name.toLowerCase().endsWith('.gif'));
}

/// A photo ready to send: at most 2048 px, JPEG, no EXIF. GIFs go as they are, to stay animated.
Future<Outgoing> photoOf(Uint8List raw, {bool gif = false}) async {
  if (gif && raw.length > maxAttachment) throw TooLarge();
  final (data, mime) = gif ? (raw, 'image/gif') : await reencode(raw, side: 2048, quality: 82);
  final (w, h) = await sizeOf(data);
  return outgoing(data, mime, width: w, height: h, thumbnail: await thumbnailOf(data));
}

/// MED-08: how a video goes. Standard and HD are re-encoded on the phone (never upscaled).
enum VideoQuality { standard, hd, original }

/// MED-08: a video from the gallery, at the quality the sender picks; over 1 GB it must be made
/// smaller. [ask] gets the original's size in bytes.
Future<Outgoing?> pickVideo(Future<VideoQuality?> Function(int size) ask) async {
  final f = await ImagePicker().pickVideo(source: ImageSource.gallery);
  if (f == null) return null;
  if (kIsWeb) {
    // A browser can't compress it: it goes as it is (M8 part 6), a big one a piece at a time.
    final size = await f.length();
    if (size > maxFile) throw TooLarge();
    final mime = mimeFor(f.name).startsWith('video/') ? mimeFor(f.name) : 'video/mp4';
    if (size >= browser.streamFrom) return outgoing(Uint8List(0), mime, path: f.path, size: size);
    return outgoing(await f.readAsBytes(), mime);
  }
  return videoFrom(f.path, ask);
}

/// A video file on the phone, at the quality the sender picks. [copy]: the file is ours (shared
/// in from another app), deleted once sent or re-encoded.
Future<Outgoing?> videoFrom(String file, Future<VideoQuality?> Function(int size) ask, {bool copy = false}) async {
  final quality = await ask(await File(file).length());
  if (quality == null) {
    if (copy) File(file).delete().ignore();
    return null;
  }
  final info = await appChannel.invokeMapMethod<String, Object?>('videoInfo', file).catchError((Object _) => null);
  final (w, h) = ((info?['width'] as int?) ?? 0, (info?['height'] as int?) ?? 0);
  var (path, temp) = (file, copy);
  if (quality != VideoQuality.original) {
    final target = quality == VideoQuality.hd ? 1080 : 720;
    final short = min(w, h);
    try {
      path = (await appChannel.invokeMethod<String>('transcodeVideo', [
        file,
        short > 0 ? min(target, short) : target,
        quality == VideoQuality.hd ? 5000000 : 2000000,
      ]))!;
      temp = true;
    } on PlatformException catch (e) {
      debugPrint('video: ${e.message}');
      throw CompressFailed();
    } finally {
      if (copy) File(file).delete().ignore();
    }
  }
  if (await File(path).length() > maxFile) {
    if (temp) File(path).delete().ignore();
    throw quality == VideoQuality.original ? TooLarge() : CompressFailed();
  }
  final still = info?['still'] as Uint8List?;
  return outgoing(
    Uint8List(0),
    path: path,
    temp: temp,
    path == file && mimeFor(file) == 'video/quicktime' ? 'video/quicktime' : 'video/mp4',
    ms: (info?['ms'] as int?) ?? 0,
    width: w,
    height: h,
    thumbnail: still == null || still.isEmpty ? null : await thumbnailOf(still),
  );
}

/// MED-10 (and MED-09 audio files): any files, sent unchanged, read one at a time as each goes.
/// One too large is skipped; [TooLarge] comes once the rest went.
Stream<Outgoing> pickFiles({bool audio = false}) async* {
  final files = await FilePicker.pickFiles(type: audio ? FileType.audio : FileType.any);
  var skipped = false;
  try {
    for (final f in files) {
      final size = f.lengthSync() ?? await f.length() ?? 0;
      if (size > maxFile) {
        skipped = true; // before reading it all
        continue;
      }
      // The browser: a big one goes from its blob: URL, a piece at a time.
      final path = kIsWeb ? (size >= browser.streamFrom ? f.uri.toString() : null) : f.path;
      yield path == null
          ? outgoing(await f.readAsBytes(), mimeFor(f.name), name: f.name)
          : outgoing(Uint8List(0), mimeFor(f.name), name: f.name, path: path, size: size);
    }
  } finally {
    unawaited(FilePicker.clearTemporaryFiles()); // the picker's plaintext copy in our cache
  }
  if (skipped) throw TooLarge();
}

enum AttachmentKind { audio, image, video, file }

AttachmentKind kindOf(AttachmentView a) => a.voiceNote || a.mimeType.startsWith('audio/')
    ? AttachmentKind.audio
    : a.mimeType.startsWith('image/')
    ? AttachmentKind.image
    : a.mimeType.startsWith('video/')
    ? AttachmentKind.video
    : AttachmentKind.file;

String formatSize(int bytes) =>
    bytes < 1 << 20 ? '${(bytes / 1024).ceil()} KB' : '${(bytes / (1 << 20)).toStringAsFixed(1)} MB';

/// MED-12: which kinds download by themselves, per network. Stored as core settings.
const _autoDefaults = {'auto_wifi': 'image', 'auto_mobile': 'image'};

Set<String> autoDownloadKinds(Core core, {required bool metered}) {
  final key = metered ? 'auto_mobile' : 'auto_wifi';
  final v = core.setting(key: key) ?? _autoDefaults[key]!;
  return v.split(',').where((s) => s.isNotEmpty).toSet();
}

void setAutoDownloadKinds(Core core, {required bool metered, required Set<String> kinds}) =>
    core.setSetting(key: metered ? 'auto_mobile' : 'auto_wifi', value: kinds.join(','));

const _app = MethodChannel('siegel/app');

Future<bool> isMetered() async {
  try {
    return await _app.invokeMethod<bool>('metered') ?? true;
  } on Object {
    return true; // unknown: be careful with data
  }
}

/// MED-12: fetches a new attachment ahead of time when the settings allow it on this network.
Future<void> autoDownload(Core core, MessageView m) async {
  final a = m.attachment;
  if (a == null || a.voiceNote || a.viewOnce) return; // voice notes on play; view-once on opening
  // Nothing from people not yet accepted downloads by itself (M7).
  if (core.chats().any((c) => c.request && listEquals(c.groupId, m.groupId))) return;
  final kind = switch (kindOf(a)) {
    AttachmentKind.image => 'image',
    AttachmentKind.video => 'video',
    _ => 'file',
  };
  if (!autoDownloadKinds(core, metered: await isMetered()).contains(kind)) return;
  try {
    await core.fetchAttachment(messageId: m.messageId);
  } on Object {
    // Shown as not downloaded; the user can tap to retry.
  }
}

/// Lets the user keep a received file: the system's save dialog, nothing opened automatically.
Future<void> saveToDevice(BuildContext context, Core core, MessageView m) async {
  try {
    final a = m.attachment!;
    final name = a.fileName.isNotEmpty
        ? a.fileName
        : 'siegel-${DateTime.now().millisecondsSinceEpoch}.${_ext(a.mimeType)}';
    if (kIsWeb && a.size.toInt() >= browser.streamFrom) {
      // Big: a piece at a time, straight into the file where the browser can.
      await browser.saveStream(name, a.mimeType, _pieces(core, m.messageId));
    } else if (kIsWeb) {
      await FilePicker.saveFile(
        fileName: name,
        bytes: await core.attachmentData(messageId: m.messageId),
      );
    } else {
      // Streamed from the decrypted copy: a 1 GB video never in memory.
      final path = await core.attachmentFile(messageId: m.messageId);
      await appChannel.invokeMethod<bool>('saveFile', [path, name, a.mimeType]);
    }
  } on CoreError catch (e) {
    if (context.mounted) showError(context, e);
  } on PlatformException {
    if (context.mounted) showError(context, const CoreError(code: 'storage'));
  }
}

/// The browser: an attachment's plaintext as it comes down; a network error tries the same
/// part again a few times, waiting longer each time.
Stream<Uint8List> _pieces(Core core, Uint8List messageId) async* {
  var first = true;
  for (var tries = 0; ;) {
    final Uint8List piece;
    try {
      piece = await core.attachmentNext(messageId: messageId, first: first);
    } on CoreError catch (e) {
      if (e.code != 'network' || ++tries > 5) rethrow;
      await Future<void>.delayed(Duration(seconds: 2 << tries));
      continue;
    }
    if (piece.isEmpty) return;
    (first, tries) = (false, 0);
    yield piece;
  }
}

String _ext(String mime) =>
    _mimes.entries.firstWhere((e) => e.value == mime, orElse: () => const MapEntry('bin', '')).key;

/// Settings key: a photo downloaded with its arrow also goes to the gallery; on unless 'off'.
const savePhotosSetting = 'save_photos';

/// A photo with its own bubble and full-screen view (not a sticker, GIF-like sticker or view-once).
bool isPhoto(MessageView m) => switch (m.attachment) {
  final a? => !m.deleted && !a.sticker && !a.viewOnce && kindOf(a) == AttachmentKind.image,
  null => false,
};

/// Phones: the photo straight into Pictures/Siegel; Android 9 asks where instead (saveToDevice).
Future<void> saveToGallery(BuildContext context, Core core, MessageView m, Uint8List data) async {
  final a = m.attachment!;
  final name = a.fileName.isNotEmpty
      ? a.fileName
      : 'siegel-${DateTime.now().millisecondsSinceEpoch}.${_ext(a.mimeType)}';
  try {
    if (await appChannel.invokeMethod<bool>('saveToGallery', [data, name, a.mimeType]) != true) {
      if (context.mounted) await saveToDevice(context, core, m);
      return;
    }
    if (context.mounted) {
      toast(context, AppLocalizations.of(context)!.savedToGallery);
    }
  } on PlatformException {
    if (context.mounted) showError(context, const CoreError(code: 'storage'));
  }
}

/// Fetches an attachment for a bubble: spinner while loading, errors as snackbars.
mixin _Fetch<T extends StatefulWidget> on State<T> {
  Uint8List? data;
  bool loading = false;

  /// Phones: the attachment as a decrypted file (videos and files up to 1 GB never go in memory).
  Future<String?> fetchFile(Core core, MessageView m) async {
    setState(() => loading = true);
    try {
      return await core.attachmentFile(messageId: m.messageId);
    } on CoreError catch (e) {
      if (mounted) showError(context, e);
      return null;
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<Uint8List?> fetch(Core core, MessageView m) async {
    if (data != null) return data;
    setState(() => loading = true);
    try {
      data = await core.attachmentData(messageId: m.messageId);
      return data;
    } on CoreError catch (e) {
      if (mounted) showError(context, e);
      return null;
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }
}

class _Held extends StatefulWidget {
  const _Held({required this.core, required this.message});
  final Core core;
  final MessageView message;

  @override
  State<_Held> createState() => _HeldState();
}

class _HeldState extends State<_Held> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) {
    if (_shown) return _attachmentView(widget.core, widget.message);
    final t = AppLocalizations.of(context)!;
    final thumb = widget.message.attachment!.thumbnail;
    return Semantics(
      button: true,
      label: t.tapToView,
      child: InkWell(
        onTap: () => setState(() => _shown = true),
        child: SizedBox(
          width: 220,
          height: 160,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (thumb.isNotEmpty)
                  ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                    child: Image.memory(thumb, fit: BoxFit.cover, excludeFromSemantics: true),
                  )
                else
                  ColoredBox(color: Theme.of(context).colorScheme.surfaceContainerHigh),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: ExcludeSemantics(
                          child: Text(
                            t.tapToView,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A sticker: large, no bubble. Stickers are small, so they always download by themselves.
class StickerMessage extends StatefulWidget {
  const StickerMessage({super.key, required this.core, required this.message});
  final Core core;
  final MessageView message;

  @override
  State<StickerMessage> createState() => _StickerMessageState();
}

class _StickerMessageState extends State<StickerMessage> with _Fetch {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) fetch(widget.core, widget.message);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final d = data;
    return SizedBox.square(
      dimension: 160,
      child: d == null
          ? Center(
              child: loading ? const CircularProgressIndicator() : Icon(Icons.image_outlined, semanticLabel: t.sticker),
            )
          : GestureDetector(
              onTap: () => _preview(context, d),
              child: Image.memory(d, fit: BoxFit.contain, gaplessPlayback: true, semanticLabel: t.sticker),
            ),
    );
  }

  /// Tap a sticker to see it big and keep it, as in WhatsApp.
  void _preview(BuildContext context, Uint8List d) {
    final t = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      builder: (s) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.memory(d, height: 220, fit: BoxFit.contain, semanticLabel: t.sticker),
              const SizedBox(height: 16),
              FilledButton.icon(
                icon: const Icon(Icons.add_reaction_outlined),
                label: Text(t.addToMyStickers),
                onPressed: () {
                  Navigator.pop(s);
                  try {
                    widget.core.addSticker(data: d, mimeType: widget.message.attachment!.mimeType, pack: '');
                    if (context.mounted) toast(context, t.stickerAdded);
                  } on CoreError catch (e) {
                    if (context.mounted) showError(context, e);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// MED-07: a photo in a bubble: the preview until downloaded (auto or on tap), then the photo.
class ImageMessage extends StatefulWidget {
  const ImageMessage({super.key, required this.core, required this.message, this.tile = false});
  final Core core;
  final MessageView message;

  /// A square in an album grid, sized by its parent.
  final bool tile;

  @override
  State<ImageMessage> createState() => _ImageMessageState();
}

class _ImageMessageState extends State<ImageMessage> with _Fetch {
  @override
  void initState() {
    super.initState();
    if (widget.core.attachmentDownloaded(messageId: widget.message.messageId)) fetch(widget.core, widget.message);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final a = widget.message.attachment!;
    final ratio = a.width > 0 && a.height > 0 ? (a.width / a.height).clamp(0.5, 2.0) : 1.0;
    final shown = data ?? (a.thumbnail.isEmpty ? null : a.thumbnail);
    return GestureDetector(
      onTap: () async {
        // The first tap only downloads, into the bubble; a downloaded photo opens full screen.
        final had = data != null;
        final d = await fetch(widget.core, widget.message);
        if (d == null || !context.mounted) return;
        if (had) {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => PhotoScreen(core: widget.core, message: widget.message),
            ),
          );
        } else if (!kIsWeb && widget.core.setting(key: savePhotosSetting) != 'off') {
          await saveToGallery(context, widget.core, widget.message, d);
        }
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: widget.tile ? null : 240,
          child: AspectRatio(
            aspectRatio: widget.tile ? 1 : ratio,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (shown != null)
                  Image.memory(
                    shown,
                    fit: BoxFit.cover,
                    cacheWidth: (240 * MediaQuery.devicePixelRatioOf(context)).round(), // not the camera's size
                    gaplessPlayback: true,
                    semanticLabel: t.photo,
                    errorBuilder: (_, e, _) {
                      debugPrint('image: $e'); // web console
                      return const Center(child: Icon(Icons.broken_image_outlined));
                    },
                  )
                else
                  ColoredBox(color: Theme.of(context).colorScheme.surfaceContainerHigh),
                if (data == null)
                  Center(
                    child: loading
                        ? const CircularProgressIndicator()
                        : CircleAvatar(
                            backgroundColor: Colors.black54,
                            child: Icon(Icons.download, color: Colors.white, semanticLabel: t.download),
                          ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Full screen, swiping sideways through the chat's photos (the newest 500 messages, as the chat).
class PhotoScreen extends StatefulWidget {
  const PhotoScreen({super.key, required this.core, required this.message});
  final Core core;
  final MessageView message;

  @override
  State<PhotoScreen> createState() => _PhotoScreenState();
}

class _PhotoScreenState extends State<PhotoScreen> {
  late final List<MessageView> _photos;
  late final PageController _pages;
  late int _at;
  bool _zoomed = false;
  int _fingers = 0; // two or more: a pinch, which the swiping mustn't take

  @override
  void initState() {
    super.initState();
    final all = [
      for (final m in widget.core.messages(groupId: widget.message.groupId, limit: 500))
        if (isPhoto(m)) m,
    ];
    final i = all.indexWhere((m) => listEquals(m.messageId, widget.message.messageId));
    _photos = i < 0 ? [widget.message] : all;
    _at = max(i, 0);
    _pages = PageController(initialPage: _at);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: _photos.length > 1 ? Text('${_at + 1} / ${_photos.length}') : null,
        actions: [
          IconButton(
            tooltip: t.saveToDevice,
            icon: const Icon(Icons.download),
            onPressed: () => saveToDevice(context, widget.core, _photos[_at]),
          ),
        ],
      ),
      body: Listener(
        onPointerDown: (_) => setState(() => _fingers++),
        onPointerUp: (_) => setState(() => _fingers = max(0, _fingers - 1)),
        onPointerCancel: (_) => setState(() => _fingers = max(0, _fingers - 1)),
        child: PageView.builder(
          controller: _pages,
          // A zoomed photo pans instead; a pinch zooms.
          physics: _zoomed || _fingers > 1 ? const NeverScrollableScrollPhysics() : null,
          itemCount: _photos.length,
          onPageChanged: (i) => setState(() => _at = i),
          itemBuilder: (_, i) => _Photo(
            key: ValueKey(base64Encode(_photos[i].messageId)),
            core: widget.core,
            message: _photos[i],
            onZoom: (z) => setState(() => _zoomed = z),
          ),
        ),
      ),
    );
  }
}

/// One photo of [PhotoScreen]: downloaded when swiped to, its preview meanwhile; pinch or
/// double-tap to zoom.
class _Photo extends StatefulWidget {
  const _Photo({super.key, required this.core, required this.message, required this.onZoom});
  final Core core;
  final MessageView message;
  final ValueChanged<bool> onZoom;

  @override
  State<_Photo> createState() => _PhotoState();
}

class _PhotoState extends State<_Photo> with _Fetch {
  final _zoom = TransformationController();
  bool _zoomed = false;
  Offset _tap = Offset.zero;

  /// Double-tap: in 2.5× around where it was tapped, or back out.
  void _toggleZoom() {
    const s = 2.5;
    _zoom.value = _zoomed
        ? Matrix4.identity()
        : (Matrix4.diagonal3Values(s, s, 1)..setTranslationRaw(-_tap.dx * (s - 1), -_tap.dy * (s - 1), 0));
  }

  @override
  void initState() {
    super.initState();
    fetch(widget.core, widget.message);
    _zoom.addListener(() {
      final z = _zoom.value.getMaxScaleOnAxis() > 1.01;
      if (z != _zoomed) {
        setState(() => _zoomed = z);
        widget.onZoom(z);
      }
    });
  }

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = data ?? widget.message.attachment!.thumbnail;
    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onDoubleTapDown: (d) => _tap = d.localPosition,
          onDoubleTap: _toggleZoom,
          child: InteractiveViewer(
            transformationController: _zoom,
            maxScale: 6,
            panEnabled: _zoomed, // unzoomed, a sideways drag goes to the next photo
            child: Center(
              child: shown.isEmpty
                  ? null
                  : Image.memory(shown, gaplessPlayback: true, semanticLabel: AppLocalizations.of(context)!.photo),
            ),
          ),
        ),
        if (loading) const Center(child: CircularProgressIndicator()),
      ],
    );
  }
}

/// MED-08: a video in a bubble: its preview and length; tap to download and play.
class VideoMessage extends StatefulWidget {
  const VideoMessage({super.key, required this.core, required this.message});
  final Core core;
  final MessageView message;

  @override
  State<VideoMessage> createState() => _VideoMessageState();
}

class _VideoMessageState extends State<VideoMessage> with _Fetch {
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final a = widget.message.attachment!;
    final ratio = a.width > 0 && a.height > 0 ? (a.width / a.height).clamp(0.5, 2.0) : 16 / 9;
    final ready = data != null || widget.core.attachmentDownloaded(messageId: widget.message.messageId);
    return GestureDetector(
      onTap: () async {
        // The browser plays from memory: one too big for that it can only save.
        if (kIsWeb && a.size.toInt() > maxAttachment) return saveToDevice(context, widget.core, widget.message);
        // Phones play as it downloads, decrypted as it plays (no decrypted copy on disk).
        Uri? url;
        if (!kIsWeb) {
          final core = widget.core;
          core.fetchAttachment(messageId: widget.message.messageId).catchError((Object e) {
            if (e is CoreError && context.mounted) showError(context, e);
          }).ignore();
          url = (await VideoServer.get()).url(core, widget.message);
        }
        final d = kIsWeb ? await fetch(widget.core, widget.message) : null;
        if ((d != null || url != null) && context.mounted) {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => _VideoScreen(core: widget.core, message: widget.message, data: d, url: url),
            ),
          );
        }
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 240,
          child: AspectRatio(
            aspectRatio: ratio,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (a.thumbnail.isNotEmpty)
                  Image.memory(a.thumbnail, fit: BoxFit.cover)
                else
                  const ColoredBox(color: Colors.black),
                Center(
                  child: loading
                      ? const CircularProgressIndicator()
                      : CircleAvatar(
                          radius: 24,
                          backgroundColor: Colors.black54,
                          child: Icon(
                            ready ? Icons.play_arrow : Icons.download,
                            color: Colors.white,
                            semanticLabel: ready ? t.play : t.download,
                          ),
                        ),
                ),
                Positioned(
                  left: 8,
                  bottom: 6,
                  child: Text(
                    ready
                        ? formatDuration(a.durationMs)
                        : '${formatDuration(a.durationMs)} · ${formatSize(a.size.toInt())}',
                    style: const TextStyle(color: Colors.white, shadows: [Shadow(blurRadius: 4)]),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: TransferBar(core: widget.core, messageId: widget.message.messageId),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Plays through [VideoServer] on phones; in the browser, from memory through a blob: URL.
class _VideoScreen extends StatefulWidget {
  const _VideoScreen({required this.core, required this.message, this.data, this.url});
  final Core core;
  final MessageView message;
  final Uint8List? data;
  final Uri? url;

  @override
  State<_VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<_VideoScreen> {
  String? _url; // the browser's blob: URL
  VideoPlayerController? _player;
  double? _dragMs; // where the slider is while it's dragged; the video seeks when let go
  bool _awake = false;

  /// The screen stays on only while it plays.
  void _onPlayer() {
    final playing = _player?.value.isPlaying ?? false;
    if (playing != _awake) unawaited(keepScreenOn(_awake = playing));
  }

  void _seekBy(Duration d) {
    final p = _player!;
    final to = p.value.position + d;
    p.seekTo(to < Duration.zero ? Duration.zero : (to > p.value.duration ? p.value.duration : to));
  }

  @override
  void initState() {
    super.initState();
    () async {
      final VideoPlayerController p;
      if (widget.url case final url?) {
        p = VideoPlayerController.networkUrl(url);
      } else {
        _url = browser.objectUrl(widget.data!, widget.message.attachment!.mimeType);
        p = VideoPlayerController.networkUrl(Uri.parse(_url!));
      }
      await p.initialize();
      if (!mounted) return p.dispose();
      p.addListener(_onPlayer);
      setState(() => _player = p);
      await p.play();
    }();
  }

  @override
  void dispose() {
    _player?.dispose();
    if (_awake) unawaited(keepScreenOn(false));
    if (_url != null) browser.revokeUrl(_url!);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final p = _player;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: t.saveToDevice,
            icon: const Icon(Icons.download),
            onPressed: () => saveToDevice(context, widget.core, widget.message),
          ),
        ],
      ),
      body: p == null
          ? const Center(child: CircularProgressIndicator())
          : ValueListenableBuilder(
              valueListenable: p,
              builder: (context, v, _) {
                final total = v.duration.inMilliseconds.toDouble();
                final at = (_dragMs ?? v.position.inMilliseconds.toDouble()).clamp(0.0, max(total, 1.0)).toDouble();
                final ended = total > 0 && v.position >= v.duration && !v.isPlaying;
                return Column(
                  children: [
                    Expanded(
                      // Tap: play or pause. Double-tap a side: 10 seconds back or on.
                      child: LayoutBuilder(
                        builder: (_, box) => GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => v.isPlaying ? p.pause() : p.play(),
                          onDoubleTapDown: (d) =>
                              _seekBy(Duration(seconds: d.localPosition.dx < box.maxWidth / 2 ? -10 : 10)),
                          onDoubleTap: () {},
                          child: Center(
                            child: AspectRatio(aspectRatio: v.aspectRatio, child: VideoPlayer(p)),
                          ),
                        ),
                      ),
                    ),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(4, 0, 16, 8),
                        child: Row(
                          children: [
                            IconButton(
                              color: Colors.white,
                              iconSize: 32,
                              tooltip: v.isPlaying ? t.pause : t.play,
                              icon: Icon(v.isPlaying ? Icons.pause : (ended ? Icons.replay : Icons.play_arrow)),
                              onPressed: () async {
                                if (v.isPlaying) return p.pause();
                                if (ended) await p.seekTo(Duration.zero);
                                await p.play();
                              },
                            ),
                            Text(formatDuration(at.round()), style: const TextStyle(color: Colors.white)),
                            Expanded(
                              child: SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  trackHeight: 4,
                                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 22),
                                ),
                                child: Slider(
                                  value: at,
                                  max: max(total, 1.0),
                                  onChangeStart: (x) => setState(() => _dragMs = x),
                                  onChanged: (x) => setState(() => _dragMs = x),
                                  onChangeEnd: (x) async {
                                    await p.seekTo(Duration(milliseconds: x.round()));
                                    if (mounted) setState(() => _dragMs = null);
                                  },
                                ),
                              ),
                            ),
                            Text(formatDuration(total.round()), style: const TextStyle(color: Colors.white)),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

/// MED-10: any other file: name and size; tap to download and save. Never opened automatically.
class FileMessage extends StatefulWidget {
  const FileMessage({super.key, required this.core, required this.message});
  final Core core;
  final MessageView message;

  @override
  State<FileMessage> createState() => _FileMessageState();
}

class _FileMessageState extends State<FileMessage> with _Fetch {
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final a = widget.message.attachment!;
    final here = data != null || widget.core.attachmentDownloaded(messageId: widget.message.messageId);
    Future<void> open() async {
      if (kIsWeb) return saveToDevice(context, widget.core, widget.message);
      final path = await fetchFile(widget.core, widget.message);
      if (path != null && context.mounted) await _open(context, widget.message, path);
    }

    return GestureDetector(
      onTap: open,
      child: SizedBox(
        width: 240,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                loading
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.insert_drive_file_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.fileName, maxLines: 2, overflow: TextOverflow.ellipsis),
                      Text(formatSize(a.size.toInt()), style: Theme.of(context).textTheme.labelSmall),
                    ],
                  ),
                ),
                // Ours, or downloaded already: open it. Otherwise download it first (Save to device
                // stays in the message menu). The browser can only save.
                if (here && !kIsWeb)
                  IconButton(tooltip: t.open, icon: const Icon(Icons.open_in_new), onPressed: open)
                else
                  IconButton(
                    tooltip: kIsWeb ? t.saveToDevice : t.download,
                    icon: const Icon(Icons.download),
                    onPressed: () async {
                      if (kIsWeb) return saveToDevice(context, widget.core, widget.message);
                      setState(() => loading = true);
                      try {
                        await widget.core.fetchAttachment(messageId: widget.message.messageId);
                      } on CoreError catch (e) {
                        if (context.mounted) showError(context, e);
                      } finally {
                        if (mounted) setState(() => loading = false);
                      }
                    },
                  ),
              ],
            ),
            TransferBar(core: widget.core, messageId: widget.message.messageId),
          ],
        ),
      ),
    );
  }
}

/// Opens a file in another app; with none for its type, says to save it instead. In the browser it
/// downloads: opened in a tab, a received HTML file would run with Siegel Web's origin and keys.
Future<void> _open(BuildContext context, MessageView m, String path) async {
  try {
    await appChannel.invokeMethod<void>('openPath', [path, m.attachment!.mimeType]);
  } on PlatformException {
    if (context.mounted) {
      toast(context, AppLocalizations.of(context)!.noAppToOpen);
    }
  }
}

/// Picks what goes in a bubble for an attachment.
/// [held]: from someone not yet accepted (a message request). Photos, videos and stickers stay
/// blurred and undownloaded until tapped (M7, docs/csa-risk-assessment.md).
Widget attachmentView(Core core, MessageView m, {bool held = false}) => m.attachment!.viewOnce
    ? ViewOnceMessage(core: core, message: m)
    : held &&
          (m.attachment!.sticker || const {AttachmentKind.image, AttachmentKind.video}.contains(kindOf(m.attachment!)))
    ? _Held(core: core, message: m)
    : _attachmentView(core, m);

Widget _attachmentView(Core core, MessageView m) => m.attachment!.sticker
    ? StickerMessage(core: core, message: m)
    : switch (kindOf(m.attachment!)) {
        AttachmentKind.audio => AudioMessage(core: core, message: m),
        AttachmentKind.image => ImageMessage(core: core, message: m),
        AttachmentKind.video => VideoMessage(core: core, message: m),
        AttachmentKind.file => FileMessage(core: core, message: m),
      };

/// MED-12 in Settings: per network, which kinds download by themselves.
class AutoDownloadTile extends StatefulWidget {
  const AutoDownloadTile({super.key, required this.core});
  final Core core;

  @override
  State<AutoDownloadTile> createState() => _AutoDownloadTileState();
}

class _AutoDownloadTileState extends State<AutoDownloadTile> {
  String _summary(AppLocalizations t, bool metered) {
    final k = autoDownloadKinds(widget.core, metered: metered);
    final names = [
      if (k.contains('image')) t.photos,
      if (k.contains('video')) t.videos,
      if (k.contains('file')) t.files,
    ];
    return '${metered ? t.onMobile : t.onWifi}: ${names.isEmpty ? t.none : names.join(', ')}';
  }

  Future<void> _edit() async {
    await showDialog<void>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, set) {
          final t = AppLocalizations.of(d)!;
          return AlertDialog(
            title: Text(t.autoDownload),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.autoDownloadHelp),
                  for (final metered in [false, true]) ...[
                    const SizedBox(height: 12),
                    Text(metered ? t.onMobile : t.onWifi, style: Theme.of(d).textTheme.titleSmall),
                    for (final (kind, label) in [('image', t.photos), ('video', t.videos), ('file', t.files)])
                      CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(label),
                        value: autoDownloadKinds(widget.core, metered: metered).contains(kind),
                        onChanged: (on) => set(() {
                          final k = autoDownloadKinds(widget.core, metered: metered);
                          on == true ? k.add(kind) : k.remove(kind);
                          setAutoDownloadKinds(widget.core, metered: metered, kinds: k);
                        }),
                      ),
                  ],
                ],
              ),
            ),
            actions: [TextButton(onPressed: () => Navigator.pop(d), child: Text(t.close))],
          );
        },
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return ListTile(
      leading: const Icon(Icons.downloading),
      title: Text(t.autoDownload),
      subtitle: Text('${_summary(t, false)}\n${_summary(t, true)}'),
      isThreeLine: true,
      onTap: _edit,
    );
  }
}

/// M9: a view-once photo's bubble: no preview, ever. The sender sees its state; the recipient
/// opens it once, on the phone, with screenshots blocked.
class ViewOnceMessage extends StatefulWidget {
  const ViewOnceMessage({super.key, required this.core, required this.message});
  final Core core;
  final MessageView message;

  @override
  State<ViewOnceMessage> createState() => _ViewOnceMessageState();
}

class _ViewOnceMessageState extends State<ViewOnceMessage> {
  bool _opened = false;
  bool _busy = false;

  Future<void> _open() async {
    final t = AppLocalizations.of(context)!;
    if (kIsWeb || widget.core.isLinkedDevice()) {
      toast(context, t.viewOnceOnPhone);
      return;
    }
    setState(() => _busy = true);
    try {
      final data = await widget.core.openViewOnce(messageId: widget.message.messageId);
      if (!mounted) return;
      setState(() => _opened = true);
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) => ViewOnceViewer(core: widget.core, data: data),
        ),
      );
    } on CoreError catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final m = widget.message;
    final a = m.attachment!;
    final opened = _opened || m.status == MessageStatus.opened;
    final available = !m.outgoing && !a.gone && !_opened;
    final label = m.outgoing
        ? (opened ? t.viewOnceOpened : t.viewOncePhoto)
        : available
        ? t.viewOncePhoto
        : opened
        ? t.viewOnceOpened
        : t.viewOnceExpired;
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _busy
            ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2))
            : Icon(available ? Icons.looks_one : Icons.looks_one_outlined, size: 22),
        const SizedBox(width: 8),
        Flexible(child: Text(label)),
      ],
    );
    return available
        ? Semantics(
            button: true,
            hint: t.viewOnceOpenHint,
            child: InkWell(
              onTap: _busy ? null : _open,
              child: Padding(padding: const EdgeInsets.all(4), child: row),
            ),
          )
        : Padding(padding: const EdgeInsets.all(4), child: row);
  }
}

/// M9: the one viewing. Nothing to save or share; screenshots and screen recording are blocked
/// while it is open (a second camera can still photograph it: the help text says so).
class ViewOnceViewer extends StatefulWidget {
  const ViewOnceViewer({super.key, required this.core, required this.data});
  final Core core;
  final Uint8List data;

  @override
  State<ViewOnceViewer> createState() => _ViewOnceViewerState();
}

class _ViewOnceViewerState extends State<ViewOnceViewer> {
  @override
  void initState() {
    super.initState();
    unawaited(secureWhile(widget.core, true));
  }

  @override
  void dispose() {
    unawaited(secureWhile(widget.core, false));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white, title: Text(t.viewOncePhoto)),
      body: Center(
        child: InteractiveViewer(
          child: Image.memory(widget.data, fit: BoxFit.contain, semanticLabel: t.viewOncePhoto),
        ),
      ),
    );
  }
}

/// M9: photos before they go, from the camera or the gallery, swiped through when several. A
/// single one can go as view once.
class PhotoSendScreen extends StatefulWidget {
  const PhotoSendScreen({super.key, required this.photos});
  final List<Outgoing> photos;

  @override
  State<PhotoSendScreen> createState() => _PhotoSendScreenState();
}

class _PhotoSendScreenState extends State<PhotoSendScreen> {
  bool _viewOnce = false;
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final photos = widget.photos;
    final one = photos.length == 1;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: one ? null : Text('${_page + 1} / ${photos.length}'),
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView(
              onPageChanged: (i) => setState(() => _page = i),
              children: [for (final p in photos) Center(child: Image.memory(p.data, fit: BoxFit.contain))],
            ),
          ),
          if (_viewOnce)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                t.viewOnceHelp,
                style: const TextStyle(color: Colors.white70),
                textAlign: TextAlign.center,
              ),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  if (one)
                    IconButton(
                      tooltip: t.viewOnce,
                      isSelected: _viewOnce,
                      color: Colors.white,
                      selectedIcon: const Icon(Icons.looks_one),
                      icon: const Icon(Icons.looks_one_outlined),
                      onPressed: () => setState(() => _viewOnce = !_viewOnce),
                    ),
                  const Spacer(),
                  FloatingActionButton(
                    tooltip: t.send,
                    onPressed: () => Navigator.pop(context, [
                      for (final p in photos)
                        outgoing(
                          p.data,
                          p.mime,
                          width: p.width,
                          height: p.height,
                          thumbnail: p.thumbnail,
                          viewOnce: one && _viewOnce,
                        ),
                    ]),
                    child: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Every photo of an album, from its "+N" square.
class AlbumScreen extends StatelessWidget {
  const AlbumScreen({super.key, required this.core, required this.photos});
  final Core core;
  final List<MessageView> photos;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('${photos.length} ${AppLocalizations.of(context)!.photos.toLowerCase()}')),
    body: ListView(
      padding: const EdgeInsets.all(12),
      children: [
        for (final p in photos)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Center(
              child: ImageMessage(core: core, message: p),
            ),
          ),
      ],
    ),
  );
}

/// An upload or download under way for this message: a thin bar, gone when it's done.
class TransferBar extends StatefulWidget {
  const TransferBar({super.key, required this.core, required this.messageId});
  final Core core;
  final Uint8List messageId;

  @override
  State<TransferBar> createState() => _TransferBarState();
}

class _TransferBarState extends State<TransferBar> {
  List<double>? _p; // [done, total]

  void _read() {
    final p = [for (final v in widget.core.transferProgress(messageId: widget.messageId)) asInt(v).toDouble()];
    final now = p.length == 2 ? p : null;
    if (mounted && !listEquals(now, _p)) setState(() => _p = now);
  }

  @override
  void initState() {
    super.initState();
    _read();
    _transferTick.addListener(_read);
  }

  @override
  void dispose() {
    _transferTick.removeListener(_read);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = _p;
    if (p == null || p[1] == 0) return const SizedBox.shrink();
    final v = p[0] / p[1];
    return Semantics(
      value: '${(v * 100).round()}%',
      child: LinearProgressIndicator(value: v, minHeight: 3),
    );
  }
}

/// One 500 ms tick for every progress bar on screen (a timer per bubble was two wake-ups a
/// second each, transfer or not), and none while the app is hidden.
// ponytail: polls; an event per part from the core if this ever shows up in battery use.
final _transferTick = _Tick();

class _Tick extends ChangeNotifier {
  Timer? _timer;
  AppLifecycleListener? _life;
  bool _shown = true;

  void _shownSet(bool shown) {
    _shown = shown;
    _set();
  }

  void _set() {
    final run = _shown && hasListeners;
    if (run == (_timer != null)) return;
    _timer?.cancel();
    _timer = run ? Timer.periodic(const Duration(milliseconds: 500), (_) => notifyListeners()) : null;
  }

  @override
  void addListener(VoidCallback l) {
    super.addListener(l);
    _life ??= AppLifecycleListener(onShow: () => _shownSet(true), onHide: () => _shownSet(false));
    _set();
  }

  @override
  void removeListener(VoidCallback l) {
    super.removeListener(l);
    _set();
  }
}

int _uploading = 0;

/// Phones: while files upload, a foreground service and its notification keep the app running with
/// the screen off or another app open (TransferService). Off when the last one is done.
Future<T> keepingAlive<T>(String note, Future<T> Function() f) async {
  if (isAndroid && _uploading++ == 0) {
    await appChannel.invokeMethod<void>('transfersStart', note).catchError((Object _) {});
  }
  try {
    return await f();
  } finally {
    if (isAndroid && --_uploading == 0) {
      appChannel.invokeMethod<void>('transfersStop').catchError((Object _) {}).ignore();
    }
  }
}

/// Phones: plays videos straight from their encrypted copy. The player asks this loopback server
/// for byte ranges and the core decrypts only those chunks, so there's no decrypted file and a
/// video starts while it's still downloading. Other apps on the phone can reach the port, but
/// every path starts with a secret made at start-up.
class VideoServer {
  VideoServer._(this._http, this._secret) {
    _http.listen(_serve);
  }
  final HttpServer _http;
  final String _secret;
  final _videos = <String, (Core, MessageView)>{};

  static Future<VideoServer>? _one;
  static Future<VideoServer> get() => _one ??= () async {
    final r = Random.secure();
    final secret = [for (var i = 0; i < 16; i++) r.nextInt(256).toRadixString(16).padLeft(2, '0')].join();
    return VideoServer._(await HttpServer.bind(InternetAddress.loopbackIPv4, 0), secret);
  }();

  Uri url(Core core, MessageView m) {
    final id = [for (final b in m.messageId) b.toRadixString(16).padLeft(2, '0')].join();
    _videos[id] = (core, m);
    return Uri.parse('http://127.0.0.1:${_http.port}/$_secret/$id');
  }

  /// Answers ranges (the player seeks with them) a megabyte at a time.
  Future<void> _serve(HttpRequest req) async {
    final res = req.response;
    final seg = req.uri.pathSegments;
    final video = seg.length == 2 && seg[0] == _secret ? _videos[seg[1]] : null;
    if (video == null) {
      res.statusCode = HttpStatus.notFound;
      return res.close().ignore();
    }
    final (core, m) = video;
    final size = m.attachment!.size.toInt();
    final (start, end) = byteRange(req.headers.value(HttpHeaders.rangeHeader), size) ?? (-1, -1);
    if (start < 0) {
      res.statusCode = HttpStatus.requestedRangeNotSatisfiable;
      res.headers.set(HttpHeaders.contentRangeHeader, 'bytes */$size');
      return res.close().ignore();
    }
    res.statusCode = req.headers.value(HttpHeaders.rangeHeader) == null ? HttpStatus.ok : HttpStatus.partialContent;
    res.headers
      ..contentType = ContentType.parse(m.attachment!.mimeType)
      ..contentLength = end - start + 1
      ..set(HttpHeaders.acceptRangesHeader, 'bytes')
      ..set(HttpHeaders.contentRangeHeader, 'bytes $start-$end/$size');
    try {
      for (var at = start; at <= end; at += 1 << 20) {
        res.add(
          await core.attachmentRange(
            messageId: m.messageId,
            offset: BigInt.from(at),
            len: BigInt.from(min(1 << 20, end - at + 1)),
          ),
        );
        await res.flush(); // throws once the player has moved on
      }
    } on Object {
      // The player seeked or closed, or the download failed: this answer ends here.
    }
    res.close().ignore();
  }
}

/// The bytes a Range header asks for of [size], inclusive; the whole without one; null when it
/// can't be met.
@visibleForTesting
(int, int)? byteRange(String? header, int size) {
  if (header == null) return size > 0 ? (0, size - 1) : null;
  final m = RegExp(r'^bytes=(\d*)-(\d*)$').firstMatch(header.trim());
  if (m == null || (m[1]!.isEmpty && m[2]!.isEmpty)) return null;
  final (from, to) = (int.tryParse(m[1]!), int.tryParse(m[2]!));
  final (start, end) = from == null ? (max(0, size - to!), size - 1) : (from, min(to ?? size - 1, size - 1));
  return start < 0 || start > end || start >= size ? null : (start, end);
}
