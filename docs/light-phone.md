# Siegel on the Light Phone III (LightOS tool)

A small Siegel for [LightOS](https://developers.thelightphone.com/): sign up, chats and groups as
text, start a chat by @username, accept message requests. Photos, voice notes and stickers show
as a line ("[Photo]"). Messages arrive while the tool is open; there is no push yet.

## How it's built

- `tool/` is a LightOS tool (Kotlin + Compose + Light's SDK), the way Light's build server wants
  it: `tool/lighttool.toml`, `tool/build.gradle.kts`, `tool/src/main/`, and `sdkVersion` in the
  root `gradle.properties`. Light's builder ignores the rest of this repo.
- The Rust core runs underneath through `core/core-jni` (`libsiegel_core.so`): JNI with JSON in
  and out (`open`, `call`, `stream`, `stop`), no JNA or reflection (Light's lint blocks both).
- Kotlin lives in package `schlk.siegel.light`, not `in.schlk…`: Light's generated code doesn't
  escape the keyword `in`. The tool's ID is still `in.schlk.siegel.light`.
- The account's database key is kept in the tool's private DataStore (LightOS gives tools no
  Keystore access yet), the database in `filesDir`, never in `files/shared` (which LightOS can
  back up to the user's cloud).

## Build

Needs the Android SDK + NDK, JDK 17, Rust with the Android targets, and `cargo install cargo-ndk`.

```sh
./scripts/light-tool.sh                     # the core (arm64 + x86_64), then the tool APK
EMULATOR=1 INSTALL=1 ./scripts/light-tool.sh # for the LightOS emulator, installed with adb
```

The script clones light-sdk at a pinned commit into `.light-sdk/` (ignored), copies `tool/` in
as its `tool` module and builds it as Light's server does (`-DlightSdk.toolOnly=true`). Bump
`LIGHT_SDK_REF` and `sdkVersion` together.

## The LightOS emulator (no phone needed)

Light's steps are in `.light-sdk/docs/system_app/README.md`. What we found doing them on an
Apple Silicon Mac (Dec 2026):

1. Image: `system-images;android-34;default;arm64-v8a` (plain AOSP, **test-keys**). The
   `google_apis` image is dev-keys and won't take the emulator app as a system app.
2. Size it like the phone in the AVD's `config.ini`: `hw.lcd.width=1080`, `hw.lcd.height=1240`,
   `hw.lcd.density=480`. Boot with `-writable-system`, then `adb root && adb remount` (first time:
   `adb disable-verity`, reboot, again).
3. Platform key: take `platform.x509.pem` and `platform.pk8` from AOSP itself
   (`android.googlesource.com/platform/build/+/refs/heads/main/target/product/security/`,
   `?format=TEXT` is base64), then Light's openssl/keytool steps into
   `.light-sdk/sdk/emulator/keys/platform.jks` (password `android`).
4. `./gradlew :sdk:emulator:assembleDebug -DlightSdk.allowAltServerPackage=true` in `.light-sdk`,
   push it to `/system/priv-app/LightOSEmulator/`.
5. **Not in Light's guide:** Android 14 won't boot until the app's privileged permissions are
   allow-listed. Push this as `/system/etc/permissions/privapp-permissions-lightos.xml`, reboot:
   ```xml
   <permissions>
       <privapp-permissions package="com.thelightphone.sdk.emulator">
           <permission name="android.permission.MEDIA_CONTENT_CONTROL"/>
           <permission name="android.permission.DELETE_PACKAGES"/>
       </privapp-permissions>
   </permissions>
   ```
6. `EMULATOR=1 INSTALL=1 ./scripts/light-tool.sh`.

Against the local stack instead of production: `adb reverse tcp:58080 tcp:58080`, then (as root)
write `http://localhost:58080` to `/data/data/in.schlk.siegel.light/files/server.txt` and
`chown` it to the app. OTPs are in the dev database (`SELECT code FROM otps …`).

## Before it can go in Light's Tool Library

- **The core library:** Light's signer accepts native code only from AARs on its
  allow-list (`allowed-dependencies.txt`; Anki's Rust backend is there). Ask
  tools@thelightphone.com to allow a Siegel core AAR, built reproducibly from this repo. Until
  then the tool runs in the emulator and sideloaded (Developer Mode), not from the library.
- **Push:** LightOS has UnifiedPush (the SDK's `LightPushService` hands a tool its endpoint and
  calls `onPushNotification`). Next step: register that endpoint with our server and send the
  content-free wake push to it, as we do with FCM and Web Push.
- **Attestation:** sign-up works while production runs without device attestation. When Play
  Integrity is turned on (`server/attest.go`), `PLATFORM_LIGHTOS` needs its own rule.
