// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Siegel';

  @override
  String get continueButton => 'Continue';

  @override
  String get welcomeTitle => 'Welcome to Siegel';

  @override
  String get historyNotice =>
      'Your messages are stored only on this phone. If you lose it, reset it or delete the app, your chat history is gone for good. There are no backups.';

  @override
  String get phoneTitle => 'Your phone number';

  @override
  String get phoneHint => '+34 600 000 000';

  @override
  String ageConfirm(int age) {
    return 'I am at least $age years old';
  }

  @override
  String get sendCode => 'Send code';

  @override
  String codeTitle(String phone) {
    return 'Enter the 6-digit code sent to $phone';
  }

  @override
  String get codeLabel => 'Code';

  @override
  String get verify => 'Verify';

  @override
  String get pinTitle => 'Registration Lock';

  @override
  String get pinHelp =>
      'This number is protected by a PIN. Enter it to continue.';

  @override
  String get pinLabel => '4-digit PIN';

  @override
  String get profileTitle => 'Your profile';

  @override
  String get usernameLabel => '@username';

  @override
  String get usernameHelp =>
      '4 to 32 characters: a–z, 0–9, _ and . Starts with a letter. This is how people find you.';

  @override
  String get displayNameLabel => 'Display name';

  @override
  String get save => 'Save';

  @override
  String get lockOfferTitle => 'Protect your account with a PIN';

  @override
  String get lockOfferBody =>
      'If someone takes over your phone number, they will also need this PIN to register it. Don\'t forget it.';

  @override
  String get setPin => 'Set PIN';

  @override
  String get skip => 'Skip';

  @override
  String get skipWarningTitle => 'Skip the PIN?';

  @override
  String get skipWarningBody =>
      'Without a PIN, anyone who gets control of your phone number (for example through a SIM swap) can take over your account and @username.';

  @override
  String get skipAnyway => 'Skip anyway';

  @override
  String get cancel => 'Cancel';

  @override
  String homeRegistered(String username) {
    return 'You are @$username';
  }

  @override
  String get settings => 'Settings';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteConfirmTitle => 'Delete your account?';

  @override
  String get deleteConfirmBody =>
      'Your account, @username and all data on our server are deleted, and this phone is wiped. This cannot be undone.';

  @override
  String get delete => 'Delete';

  @override
  String get errPhoneInvalid => 'That doesn\'t look like a valid phone number.';

  @override
  String get errRateLimited =>
      'Too many attempts. Please wait and try again later.';

  @override
  String get errOtpInvalid => 'Wrong or expired code.';

  @override
  String get errLockInvalid => 'Wrong PIN.';

  @override
  String get errLockLocked => 'Too many wrong PINs. Try again in 24 hours.';

  @override
  String get errUsernameInvalid => 'That username isn\'t allowed.';

  @override
  String get errUsernameTaken => 'That username is taken.';

  @override
  String get errUsernameTooSoon =>
      'You can change your username once every 30 days.';

  @override
  String get errPinInvalid => 'The PIN must be exactly 4 digits.';

  @override
  String get errDisplayNameInvalid => 'Enter a name of 1 to 64 characters.';

  @override
  String get errNetwork => 'Can\'t reach the server. Check your connection.';

  @override
  String get errGeneric => 'Something went wrong. Please try again.';

  @override
  String get appLock => 'App lock';

  @override
  String get appLockSubtitle =>
      'Require your fingerprint, face or phone passcode to open Siegel.';

  @override
  String get lockAfter => 'Lock after';

  @override
  String get lockImmediately => 'Immediately';

  @override
  String lockMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String lockHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String get screenSecurity => 'Screen security';

  @override
  String get screenSecuritySubtitle =>
      'Block screenshots and screen recording of Siegel.';

  @override
  String get lockedTitle => 'Siegel is locked';

  @override
  String get unlock => 'Unlock';

  @override
  String get unlockReason => 'Unlock Siegel';

  @override
  String get errNoDeviceLock =>
      'Couldn\'t verify it\'s you. Set up a screen lock on your phone first.';

  @override
  String get appLogo => 'Siegel logo';

  @override
  String get chatsTitle => 'Chats';

  @override
  String get newChat => 'New chat';

  @override
  String get noChats => 'No chats yet. Start one with someone\'s @username.';

  @override
  String get newContact => 'New contact';

  @override
  String get messageHint => 'Message';

  @override
  String get send => 'Send';

  @override
  String get startChat => 'Start chat';

  @override
  String get errUsernameNotFound => 'No one has that username.';

  @override
  String get errNoKeyPackages =>
      'That account can\'t receive messages right now. Try again later.';

  @override
  String get errTextInvalid => 'Messages can be up to 64 KB of text.';

  @override
  String get messageRequests => 'Message requests';

  @override
  String messageRequestsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count message requests',
      one: '1 message request',
    );
    return '$_temp0';
  }

  @override
  String get noRequests => 'No message requests.';

  @override
  String requestBanner(String name) {
    return '$name wants to chat with you. They won\'t see your name or know you read this until you accept.';
  }

  @override
  String get accept => 'Accept';

  @override
  String get block => 'Block';

  @override
  String blockConfirmTitle(String name) {
    return 'Block $name?';
  }

  @override
  String get blockConfirmBody =>
      'They won\'t be able to message you or start new chats, and they won\'t be told.';

  @override
  String get errRequestPending => 'Accept the request before replying.';

  @override
  String get reply => 'Reply';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get edit => 'Edit';

  @override
  String get editing => 'Editing message';

  @override
  String get edited => 'edited';

  @override
  String get editHistory => 'Edit history';

  @override
  String get deleteForMe => 'Delete for me';

  @override
  String get deleteForEveryone => 'Delete for everyone';

  @override
  String get deleteForEveryoneBody =>
      'The message is replaced with \"This message was deleted\" for everyone in this chat. Someone using a modified app could still keep a copy.';

  @override
  String get messageDeleted => 'This message was deleted';

  @override
  String get originalMissing => 'Original message not available';

  @override
  String get you => 'You';

  @override
  String get typing => 'typing…';

  @override
  String get notSentRetry => 'Not sent. Tap to retry.';

  @override
  String get statusSending => 'Sending';

  @override
  String get statusSent => 'Sent';

  @override
  String get statusDelivered => 'Delivered';

  @override
  String get statusRead => 'Read';

  @override
  String get readReceipts => 'Read receipts';

  @override
  String get readReceiptsHelp =>
      'If you turn these off, you won\'t see when others read your messages either.';

  @override
  String get sendingFiles => 'Sending files…';

  @override
  String get linkPreviews => 'Link previews';

  @override
  String get linkPreviewsHelp =>
      'Your phone fetches a card for the first link you send, so that site sees your connection. Siegel\'s server never sees the link, and the people you send it to don\'t load anything.';

  @override
  String get typingIndicators => 'Typing indicators';

  @override
  String get typingIndicatorsHelp =>
      'If you turn these off, you won\'t see when others are typing either.';

  @override
  String get errNotAllowed => 'That\'s no longer possible for this message.';

  @override
  String get close => 'Close';

  @override
  String get safetyNumber => 'Safety number';

  @override
  String safetyNumberHelp(String name) {
    return 'Compare these numbers with $name, or scan their code when you\'re together. If they match, nobody is in the middle of your chat.';
  }

  @override
  String get safetyNumberUnavailable =>
      'The safety number isn\'t available yet.';

  @override
  String get scanCode => 'Scan their code';

  @override
  String get verified => 'Verified';

  @override
  String get verifiedDone => 'Verified. The safety number matches.';

  @override
  String verifyMismatch(String name) {
    return 'This code doesn\'t match. Make sure you scan $name\'s code for this chat.';
  }

  @override
  String keyChanged(String name) {
    return '$name\'s safety number changed, for example because they reinstalled Siegel or got a new phone. Tap to compare.';
  }

  @override
  String get blockedPeople => 'Blocked people';

  @override
  String get noBlocked => 'You haven\'t blocked anyone.';

  @override
  String get unblock => 'Unblock';

  @override
  String get notificationChannel => 'Messages';

  @override
  String get errAttestation =>
      'This copy of Siegel couldn\'t be verified. Install it from Google Play and try again.';

  @override
  String get theme => 'Theme';

  @override
  String get selected => 'Selected';

  @override
  String get themeSiegel => 'Seal. The green of our logo.';

  @override
  String get themeDrache => 'Dragon. Deep red, a little fierce.';

  @override
  String get themeLoewe => 'Lion. Old gold, like a coat of arms.';

  @override
  String get themeLindwurm =>
      'The serpent dragon of Alpine legend. Teal and scales.';

  @override
  String get themeSchnee => 'Snow. Quiet, pale blue.';

  @override
  String get themeKrampus => 'The Alpine winter demon. Ember orange.';

  @override
  String get themeNordlicht => 'Northern lights. Violet with a shimmer.';

  @override
  String get themeFernweh => 'The longing for faraway places. Open-sea blue.';

  @override
  String get mute => 'Mute notifications';

  @override
  String get messageInfo => 'Message info';

  @override
  String sentAt(String when) {
    return 'Sent $when';
  }

  @override
  String get newGroup => 'New group';

  @override
  String get groupName => 'Group name';

  @override
  String get group => 'Group';

  @override
  String get addPeople => 'Add people';

  @override
  String get addPeopleHint => '@username, then Add';

  @override
  String get add => 'Add';

  @override
  String get create => 'Create';

  @override
  String membersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String get groupInfo => 'Group info';

  @override
  String get admin => 'Admin';

  @override
  String get makeAdmin => 'Make admin';

  @override
  String get removeAdmin => 'Remove as admin';

  @override
  String get removeFromGroup => 'Remove from group';

  @override
  String get leaveGroup => 'Leave group';

  @override
  String get leaveGroupBody =>
      'You won\'t get new messages from this group. The chat stays on this phone.';

  @override
  String get leftGroup => 'You\'re no longer in this group.';

  @override
  String get onlyAdminsEditInfo =>
      'Only admins can edit the group name and photo';

  @override
  String get onlyAdminsAdd => 'Only admins can add members';

  @override
  String get rename => 'Rename';

  @override
  String isTyping(String name) {
    return '$name is typing…';
  }

  @override
  String get someone => 'Someone';

  @override
  String evCreated(String actor) {
    return '$actor created the group';
  }

  @override
  String evAdded(String actor, String targets) {
    return '$actor added $targets';
  }

  @override
  String evRemoved(String actor, String targets) {
    return '$actor removed $targets';
  }

  @override
  String evLeft(String actor) {
    return '$actor left';
  }

  @override
  String evRenamed(String actor, String targets) {
    return '$actor renamed the group to $targets';
  }

  @override
  String evAdminAdded(String actor, String targets) {
    return '$actor made $targets an admin';
  }

  @override
  String evAdminRemoved(String actor, String targets) {
    return '$actor removed $targets as admin';
  }

  @override
  String evSettings(String actor) {
    return '$actor changed the group settings';
  }

  @override
  String get inviteBanner =>
      'You were added to this group by someone who isn\'t in your contacts. Members won\'t see your name until you accept.';

  @override
  String get decline => 'Decline';

  @override
  String get groupAdds => 'Who can add me to groups';

  @override
  String get groupAddsEveryone => 'Everyone';

  @override
  String get groupAddsContacts => 'My contacts';

  @override
  String get groupAddsHelp =>
      'Anyone else sends you an invite to accept or decline.';

  @override
  String get muteFor8h => 'For 8 hours';

  @override
  String get muteFor1w => 'For 1 week';

  @override
  String get muteAlways => 'Always';

  @override
  String get unmute => 'Unmute';

  @override
  String mutedUntil(String when) {
    return 'Muted until $when';
  }

  @override
  String get muted => 'Muted';

  @override
  String get errGroupLeft => 'You\'re no longer in this group.';

  @override
  String get errGroupTooLarge => 'Groups can have up to 256 members.';

  @override
  String get errNameInvalid => 'Group names have 1 to 64 characters.';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get orStartChat => 'Or start a chat with someone\'s @username';

  @override
  String get errPeerOutdated =>
      'Someone you added has an old version of Siegel. They need to update before joining a group.';

  @override
  String get resendCode => 'Resend code';

  @override
  String resendIn(String time) {
    return 'Resend code in $time';
  }

  @override
  String get codeResent => 'Code sent again.';

  @override
  String get errResendTooSoon =>
      'Please wait a little before asking for another code.';

  @override
  String get updateAvailable => 'A new version of Siegel is available.';

  @override
  String get update => 'Update';

  @override
  String get later => 'Later';

  @override
  String get updateRequired =>
      'This version of Siegel is no longer supported. Update to keep using it.';

  @override
  String get myLink => 'My link';

  @override
  String get myLinkSubtitle =>
      'People who open it chat with you straight away, no request.';

  @override
  String get myLinkHelp =>
      'Anyone with this link or code can start a chat with you, without a message request. Scanning it in person also verifies you.';

  @override
  String get showLink => 'Show code';

  @override
  String get share => 'Share';

  @override
  String get resetLink => 'Reset link';

  @override
  String get resetLinkBody =>
      'Your old link and code stop skipping the message request. Share the new one with people you want to hear from.';

  @override
  String get scanQr => 'Scan a QR code';

  @override
  String get errLinkInvalid => 'That isn\'t a Siegel link.';

  @override
  String get errLinkKeyMismatch =>
      'This link doesn\'t match this person\'s key. Don\'t trust this chat; ask them for a new link.';

  @override
  String joinGroupTitle(String name) {
    return 'Join $name?';
  }

  @override
  String get join => 'Join';

  @override
  String get inviteLinks => 'Invite links';

  @override
  String get newInviteLink => 'Create invite link';

  @override
  String get inviteLinkHelp =>
      'Anyone with this link or code can join the group straight away, for one week. You can remove people afterwards, or revoke the link.';

  @override
  String expiresOn(String when) {
    return 'Expires $when';
  }

  @override
  String get revoke => 'Revoke';

  @override
  String get errLinkStale =>
      'The group just changed. Try the link again in a moment.';

  @override
  String get errGroupOutOfSync =>
      'This group is out of sync on this device, so changes to it can\'t be sent. Another admin can make the change for now.';

  @override
  String get errInviteNotFound => 'This link has expired or was revoked.';

  @override
  String get errAlreadyMember => 'You\'re already in this group.';

  @override
  String get voiceMessage => 'Voice message';

  @override
  String get recordVoice => 'Record a voice message';

  @override
  String get recording => 'Recording';

  @override
  String get attachAudio => 'Send an audio file';

  @override
  String get micDenied =>
      'Siegel needs the microphone to record voice messages. You can allow it in the system settings.';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get errAttachmentExpired =>
      'This attachment is no longer on the server. Ask the sender to send it again.';

  @override
  String get errAttachmentCorrupt =>
      'This attachment was damaged on the way and can\'t be opened.';

  @override
  String get errAttachmentTooLarge => 'Files can be up to 1 GB.';

  @override
  String get keepTabOpen =>
      'Keep this tab open until it\'s sent: closing or leaving it stops the upload.';

  @override
  String get errUploadFailed => 'The upload didn\'t finish. Try again.';

  @override
  String get profilePhoto => 'Profile photo';

  @override
  String get choosePhoto => 'Choose a photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get errAvatarInvalid =>
      'That picture can\'t be used. Try another one.';

  @override
  String evAvatar(String actor) {
    return '$actor changed the group photo';
  }

  @override
  String get themeEdelweiss =>
      'Edelweiss, the Alpine star flower. Snow white into silver.';

  @override
  String get photo => 'Photo';

  @override
  String get video => 'Video';

  @override
  String get file => 'File';

  @override
  String get attach => 'Attach';

  @override
  String get download => 'Download';

  @override
  String get open => 'Open';

  @override
  String get saveToDevice => 'Save to device';

  @override
  String get forward => 'Forward';

  @override
  String get forwardTo => 'Forward to…';

  @override
  String get forwarded => 'Forwarded';

  @override
  String get compressVideoMust =>
      'This video is over 1 GB, the most Siegel can send. Pick a smaller quality to send it.';

  @override
  String get videoQuality => 'Send the video in';

  @override
  String get qualityStandard => 'Standard quality';

  @override
  String get qualityStandardHelp => 'Smaller and quickest to send';

  @override
  String get qualityHd => 'HD';

  @override
  String get qualityHdHelp => 'Sharper, about twice the size';

  @override
  String get qualityOriginal => 'Original';

  @override
  String qualityOriginalHelp(String size) {
    return 'As it is: $size';
  }

  @override
  String get autoDownload => 'Auto-download';

  @override
  String get autoDownloadHelp =>
      'What downloads by itself when it arrives. Voice messages download when you play them.';

  @override
  String get onWifi => 'On Wi-Fi';

  @override
  String get onMobile => 'On mobile data';

  @override
  String get photos => 'Photos';

  @override
  String get videos => 'Videos';

  @override
  String get files => 'Files';

  @override
  String get none => 'Nothing';

  @override
  String get errAttachmentInvalid => 'That file can\'t be sent.';

  @override
  String get findContacts => 'Find contacts';

  @override
  String get findContactsIntro =>
      'See which people in your phone\'s contacts use Siegel and turned on \"Let people who have my number find me\". Their numbers are checked in a way that hides them from the server, and nothing from your contacts is stored there.';

  @override
  String get checkContacts => 'Check my contacts';

  @override
  String get contactsDenied =>
      'Siegel can\'t read your contacts. You can allow it in your phone\'s settings.';

  @override
  String get noContactsFound =>
      'None of your contacts can be found yet. People show up here once they turn on \"Let people who have my number find me\".';

  @override
  String get discoverable => 'Let people who have my number find me';

  @override
  String get discoverableHelp =>
      'People with your number in their contacts can see your @username. Your number isn\'t shown to anyone.';

  @override
  String get myNumberTitle => 'Your phone number';

  @override
  String get myNumberHelp => 'The number you registered with';

  @override
  String get errPhoneMismatch =>
      'That isn\'t the number this account was registered with.';

  @override
  String get sourceCode => 'Source code';

  @override
  String get sourceCodeHelp => 'Siegel is free software (AGPL-3.0)';

  @override
  String get changeNumber => 'Change number';

  @override
  String get changeNumberHelp =>
      'Your chats, groups, contacts and @username stay as they are. Nobody is told your new number.';

  @override
  String get newNumber => 'New phone number';

  @override
  String numberChanged(String number) {
    return 'Your number is now $number.';
  }

  @override
  String get noNumber =>
      'No phone number: add one so you can recover your account';

  @override
  String get numberRemovedTitle => 'Your number moved to another account';

  @override
  String get numberRemovedBody =>
      'Your number was verified on another Siegel account. Your account still works; add a number in Settings so you can recover it later.';

  @override
  String get errNumberChangeTooSoon =>
      'You can change your number once every 7 days.';

  @override
  String get errNumberSame => 'That\'s already your number.';

  @override
  String get skTitle => 'What Siegel knows about me';

  @override
  String get skHelp => 'Everything the server holds about your account';

  @override
  String get skIntro =>
      'This is everything Siegel\'s server holds about your account, fetched just now. It can\'t read your messages, your contacts or your profile.';

  @override
  String get skAccount => 'Account';

  @override
  String get skCreated => 'Account created';

  @override
  String get skPhone => 'Phone number';

  @override
  String skPhoneHash(String hash) {
    return 'Kept only as a code that can\'t be turned back into your number: $hash';
  }

  @override
  String get skNumberChanged => 'Number last changed';

  @override
  String get skUsername => 'Username';

  @override
  String skUsernameSince(String username, String day) {
    return '@$username, since $day';
  }

  @override
  String get skReleased => 'Old usernames you can still take back';

  @override
  String get skIdentityKey => 'Identity key';

  @override
  String skIdentityKeyHelp(String key) {
    return 'Public. Others use it to check that messages really come from you: $key';
  }

  @override
  String get skOn => 'On';

  @override
  String get skOff => 'Off';

  @override
  String get skProfile => 'Profile';

  @override
  String get skProfileStored =>
      'Your name and about, encrypted. Only people you chat with can read them.';

  @override
  String get skProfilePicture => 'Profile picture';

  @override
  String get skPictureStored =>
      'Encrypted. Only people you chat with can see it.';

  @override
  String get skChecked => 'Contact numbers checked recently';

  @override
  String skCheckedCount(int count) {
    return '$count. Only how many, never which ones.';
  }

  @override
  String get skDevices => 'Devices';

  @override
  String get skThisDevice => 'This phone';

  @override
  String get skOtherDevice => 'Another device';

  @override
  String skLastSeen(String platform, String day) {
    return '$platform, last connected $day';
  }

  @override
  String skQueued(int count) {
    return 'Encrypted messages waiting: $count';
  }

  @override
  String skKeys(int count) {
    return 'Keys for starting chats: $count';
  }

  @override
  String get skPushYes => 'Notification token: stored';

  @override
  String get skPushNo => 'Notification token: none';

  @override
  String get skCopyJson => 'Copy as JSON';

  @override
  String unreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread messages',
      one: '1 unread message',
    );
    return '$_temp0';
  }

  @override
  String get messageOptions => 'Message options';

  @override
  String get themeKraehe => 'Crow. Midnight blue into black.';

  @override
  String get chatBackground => 'Chat background';

  @override
  String get backgroundPattern => 'The theme\'s pattern';

  @override
  String get backgroundPlain => 'Plain';

  @override
  String get backgroundPhoto => 'My photo';

  @override
  String get archive => 'Archive';

  @override
  String get unarchive => 'Unarchive';

  @override
  String get archived => 'Archived';

  @override
  String get noArchived => 'No archived chats.';

  @override
  String unreadChats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chats with unread messages',
      one: '1 chat with unread messages',
    );
    return '$_temp0';
  }

  @override
  String get deleteChat => 'Delete chat';

  @override
  String deleteChatTitle(String name) {
    return 'Delete the chat with $name?';
  }

  @override
  String get deleteChatBody =>
      'Its messages are deleted from this phone. If they write again, the chat comes back.';

  @override
  String leaveAndDeleteTitle(String name) {
    return 'Leave $name and delete the chat?';
  }

  @override
  String get leaveAndDeleteBody =>
      'Members see that you left. The messages are deleted from this phone.';

  @override
  String get moreReactions => 'More reactions';

  @override
  String get sticker => 'Sticker';

  @override
  String get stickers => 'Stickers';

  @override
  String get emoji => 'Emoji';

  @override
  String get keyboard => 'Keyboard';

  @override
  String get textSize => 'Text size';

  @override
  String get textSizeDefault => 'Default';

  @override
  String get textSizeLarge => 'Large';

  @override
  String get textSizeXl => 'Extra large';

  @override
  String get myStickers => 'Mine';

  @override
  String get noStickers =>
      'Make one from a photo, or long-press a sticker in a chat and add it here.';

  @override
  String get stickerFromPhoto => 'From a photo';

  @override
  String get importStickerPack => 'Import pack';

  @override
  String removeStickerPack(String pack) {
    return 'Remove the pack $pack';
  }

  @override
  String get removeSticker => 'Remove this sticker?';

  @override
  String get addToMyStickers => 'Add to my stickers';

  @override
  String get stickerAdded => 'Added to your stickers.';

  @override
  String get errStickerInvalid =>
      'That can\'t be a sticker: WebP or PNG, up to 1 MB.';

  @override
  String get termsAndGuidelines => 'Terms and community guidelines';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get terms => 'Terms';

  @override
  String get guidelines => 'Guidelines';

  @override
  String get agreeToTerms => 'By continuing you accept our';

  @override
  String get birthMonth => 'Birth month';

  @override
  String get birthYear => 'Birth year';

  @override
  String get birthTitle => 'When were you born?';

  @override
  String get birthWhy =>
      'Siegel protects people under 18: strangers can\'t find them by @username, and only their contacts can add them to groups. Your birth date stays on this phone; we only learn whether you\'re under 18.';

  @override
  String tooYoung(int age) {
    return 'Siegel is for people aged $age and over.';
  }

  @override
  String get groupAddsMinor => 'Contacts only: you\'re under 18.';

  @override
  String get skMinor => 'Under 18';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get tapToView => 'From someone you haven\'t accepted. Tap to view.';

  @override
  String get report => 'Report';

  @override
  String get reportGroup => 'Report group';

  @override
  String get reportWhy => 'What\'s wrong?';

  @override
  String get reportSpam => 'Spam or scam';

  @override
  String get reportHarassment => 'Harassment or threats';

  @override
  String get reportHate => 'Hate';

  @override
  String get reportChildSafety => 'Sexual content involving a minor';

  @override
  String get reportNonConsensual => 'Other sexual content without consent';

  @override
  String get reportViolence => 'Violence or terrorism';

  @override
  String get reportImpersonation => 'Pretending to be someone else';

  @override
  String get reportOther => 'Something else';

  @override
  String get reportChildSafetyHelp =>
      'We look at these first, within 24 hours. If you\'re under 18, please also tell an adult you trust. You\'ve done nothing wrong.';

  @override
  String reportMessages(int count, int max) {
    return 'Messages to send ($count of $max)';
  }

  @override
  String get reportReadable =>
      'These messages will be sent to Siegel\'s moderators, readable. The person isn\'t told who reported them.';

  @override
  String get reportNote => 'Anything else we should know? (optional)';

  @override
  String reportAlsoBlock(String name) {
    return 'Also block $name';
  }

  @override
  String get reportSend => 'Send report';

  @override
  String get reportSent => 'Thanks. Your report was sent.';

  @override
  String get reportAndBlock => 'Report and block';

  @override
  String get errReportsUnavailable =>
      'Reporting isn\'t available yet. Write to us at the address on the Terms page.';

  @override
  String get errReportInvalid => 'That report couldn\'t be sent.';

  @override
  String get suspendedTitle => 'Your account is suspended';

  @override
  String suspendedUntil(String date) {
    return 'You can\'t send or receive messages until $date.';
  }

  @override
  String noticeRule(String rule) {
    return 'Rule: $rule';
  }

  @override
  String get appealHow =>
      'Think this is a mistake? Write to the address on our Terms page. A person reviews every appeal.';

  @override
  String get usernameRemoved =>
      'Your @username was removed by our moderators. Choose a new one.';

  @override
  String get errNumberBanned =>
      'This number can\'t use Siegel. Think this is a mistake? Write to the address on our Terms page.';

  @override
  String get stickerText => 'Text';

  @override
  String get editSticker => 'Edit sticker';

  @override
  String get addText => 'Add text';

  @override
  String get stickerTextHelp =>
      'Drag text to move it; double-tap to change it.';

  @override
  String get removeText => 'Remove text';

  @override
  String get importStickers => 'Import';

  @override
  String get fromWhatsApp => 'From WhatsApp';

  @override
  String get whatsappStickers => 'WhatsApp stickers';

  @override
  String get noWhatsAppStickers =>
      'No WhatsApp stickers there. Next time, choose the folder named “WhatsApp Stickers”.';

  @override
  String stickersAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stickers added.',
      one: '1 sticker added.',
      zero: 'No stickers found there.',
    );
    return '$_temp0';
  }

  @override
  String reportsReviewed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'We reviewed $count of your reports. Thank you for telling us.',
      one: 'We reviewed your report. Thank you for telling us.',
    );
    return '$_temp0';
  }

  @override
  String get linkedDevices => 'Linked devices';

  @override
  String get linkedDevicesHint => 'Use Siegel in a browser';

  @override
  String get linkedDevicesHelp =>
      'Use Siegel on up to 4 other devices, like a browser at web.siegel.schlk.in. They get new messages from the moment you link them, not your history.';

  @override
  String get thisIsLinked =>
      'This is a linked device. Link or unlink devices from your phone.';

  @override
  String get mainPhone => 'Phone';

  @override
  String get thisDevice => 'This device';

  @override
  String lastActive(String day) {
    return 'Last active $day';
  }

  @override
  String get linkDevice => 'Link a device';

  @override
  String linkDeviceTitle(String name) {
    return 'Link $name?';
  }

  @override
  String get linkDeviceBody =>
      'It will be able to read and send your messages from now on, until you unlink it. Only link devices you trust.';

  @override
  String deviceLinked(String name) {
    return '$name is linked.';
  }

  @override
  String get unlink => 'Unlink';

  @override
  String unlinkTitle(String name) {
    return 'Unlink $name?';
  }

  @override
  String get unlinkBody =>
      'It stops receiving your messages at once and forgets everything on it.';

  @override
  String get tooManyDevices =>
      'You can link up to 4 devices. Unlink one first.';

  @override
  String get errLinkExpired =>
      'That code has expired. Show a new one on the device and scan again.';

  @override
  String get searchCountry => 'Search for a country or code';

  @override
  String get chooseCountry => 'Choose your country';

  @override
  String get phoneHintNational => 'Your number, as you\'d dial it at home';

  @override
  String smsGoesTo(String number, String country) {
    return 'We\'ll text $number ($country).';
  }

  @override
  String get webPinCreateTitle => 'Choose a PIN for this browser';

  @override
  String get webPinCreateBody =>
      'Siegel asks for it each time you open it here. 4 to 6 digits. It stays in this browser; if you forget it, link the browser again.';

  @override
  String get webPinConfirm => 'Enter it again';

  @override
  String get webPinMismatch => 'The PINs don\'t match.';

  @override
  String get webPinEnterTitle => 'Enter your PIN';

  @override
  String webPinWrong(int left) {
    return 'Wrong PIN. $left tries left before Siegel forgets this browser.';
  }

  @override
  String get webUnlock => 'Unlock';

  @override
  String get webForgotPin => 'Forgot the PIN? Link again';

  @override
  String get webLinkTitle => 'Link this browser';

  @override
  String get webLinkBody =>
      'On your phone, open Siegel → Settings → Linked devices → Link a device, and scan this code.';

  @override
  String get webLinkWaiting => 'Waiting for your phone…';

  @override
  String get webExpired =>
      'This browser wasn\'t used for 14 days, so it was unlinked. Link it again from your phone.';

  @override
  String get unlinkThisBrowser => 'Unlink this browser';

  @override
  String get unlinkThisBrowserBody =>
      'Siegel forgets your chats in this browser. Your phone and your account stay as they are.';

  @override
  String get webPinLabel => 'PIN (4 to 6 digits)';

  @override
  String get errVideoCompress =>
      'This video couldn\'t be made smaller, or it\'s still over 1 GB. Trim it first, or send a shorter one.';

  @override
  String get mostUsedStickers => 'Most used';

  @override
  String get webNotifications => 'Notifications in this browser';

  @override
  String get webNotificationsHelp =>
      'When the tab is closed, a notice says a message is waiting. It can\'t say who or what: our server doesn\'t know.';

  @override
  String get webNotificationsBlocked =>
      'The browser didn\'t allow notifications for Siegel. Allow them in the site\'s settings, then try again.';

  @override
  String get noChatOpen => 'Choose a chat on the left.';

  @override
  String get camera => 'Camera';

  @override
  String get viewOnce => 'View once';

  @override
  String get viewOncePhoto => 'Photo · view once';

  @override
  String get viewOnceOpened => 'Opened';

  @override
  String get viewOnceExpired => 'Not opened in time';

  @override
  String get viewOnceOpenHint => 'Opens once, then it is gone';

  @override
  String get viewOnceOnPhone => 'View-once photos open on your phone only.';

  @override
  String get viewOnceHelp =>
      'They can open it once, on their phone, with screenshots blocked; then it\'s gone for both of you. Not opened within 14 days, it\'s gone too. Someone could still photograph the screen with another camera.';

  @override
  String get errViewOnceGone => 'This view-once photo can\'t be opened again.';

  @override
  String get gifs => 'GIFs';

  @override
  String get searchGifs => 'Search GIPHY';

  @override
  String get noGifs => 'No GIFs found.';

  @override
  String get gifsUnavailable =>
      'GIFs aren\'t available right now. Try again later.';

  @override
  String get gifsPrivacy =>
      'Searches go through Siegel\'s server, so GIPHY never sees you. The GIF is sent end-to-end encrypted, like a photo.';

  @override
  String get savedMessages => 'Saved messages';

  @override
  String get scrollToBottom => 'Scroll to the newest message';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInHelp =>
      'Moving to a new phone? Enter your account\'s number. Your @username stays, so people can still reach you, and groups add you back as their members come online. If you set a Registration Lock PIN, you\'ll be asked for it.\n\nChats and contacts don\'t move: they\'re only ever on your phone. Your old phone is signed out and its chats are erased.';

  @override
  String get location => 'Location';

  @override
  String get openInMaps => 'Open in maps';

  @override
  String get sendLocationTitle => 'Send your location?';

  @override
  String sendLocationBody(int meters) {
    return 'Accurate to about $meters m. Everyone in this chat will see it.';
  }

  @override
  String get errLocation =>
      'Couldn\'t find your location. Check that location is on and Siegel may use it.';

  @override
  String get searchMessages => 'Search messages';

  @override
  String get noMessagesFound => 'No messages found';

  @override
  String get noAppToOpen =>
      'No app on this phone opens this kind of file. Save it with the download button instead.';

  @override
  String get liveLocation => 'Live location';

  @override
  String liveUntil(String time) {
    return 'Live until $time';
  }

  @override
  String get liveEnded => 'Live location ended';

  @override
  String get stopSharing => 'Stop sharing';

  @override
  String get currentLocation => 'Current location';

  @override
  String liveFor(int minutes) {
    return 'Live, $minutes min';
  }

  @override
  String get sharingLiveLocation => 'Sharing your live location';

  @override
  String get savePhotos => 'Save downloaded photos';

  @override
  String get savePhotosHelp =>
      'A photo you download with its arrow also goes to your phone\'s gallery (Pictures/Siegel).';

  @override
  String get savedToGallery => 'Saved to your gallery';

  @override
  String get viewPhoto => 'View photo';

  @override
  String get archivedHint =>
      'Archived. Pull down the chat list to see archived chats.';

  @override
  String get sendTo => 'Send to…';

  @override
  String get addToStickers => 'Add to my stickers';

  @override
  String get reactions => 'Reactions';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get searchInChat => 'Search this chat';

  @override
  String get repairChat => 'Repair chat';

  @override
  String get repairChatHelp =>
      'If your messages stop reaching this person while theirs still reach you, this starts a fresh secure session with them and sends again the messages they haven\'t received. Your chat history stays.';

  @override
  String chatRepaired(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Chat repaired. $count messages sent again.',
      one: 'Chat repaired. 1 message sent again.',
      zero: 'Chat repaired.',
    );
    return '$_temp0';
  }

  @override
  String get tapToRemove => 'Tap to remove';
}
