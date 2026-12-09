#!/bin/sh
# Builds the Light Phone tool (docs/light-phone.md) the way Light's builder does: tool/ as the
# `tool` module of a light-sdk checkout pinned below, after the Rust core is cross-compiled
# into tool/src/main/jniLibs (cargo-ndk; arm64 for phones, x86_64 for the emulator).
#   EMULATOR=1  build for the LightOS emulator app (serverPackage + allowAltServerPackage)
#   INSTALL=1   install on the connected device/emulator (adb)
set -eu
LIGHT_SDK_REF=f43c5f5c499aec12dde77fe9a44aeb9f5323da7e # light-sdk main, 2026-12-04 (SDK 0.4.2)
root=$(cd "$(dirname "$0")/.." && pwd)
sdk="$root/.light-sdk"

[ -d "$sdk/.git" ] || git clone -q https://github.com/lightphone/light-sdk.git "$sdk"
git -C "$sdk" fetch -q origin "$LIGHT_SDK_REF"
git -C "$sdk" checkout -q --force "$LIGHT_SDK_REF"

(cd "$root/core" && cargo ndk -t arm64-v8a -t x86_64 -P 34 -o "$root/tool/src/main/jniLibs" \
    build --release -p core-jni)

rsync -a --delete "$root/tool/" "$sdk/tool/"
extra=""
if [ "${EMULATOR:-}" = 1 ]; then
    sed -i.bak 's/^serverPackage = .*/serverPackage = "com.thelightphone.sdk.emulator"/' "$sdk/tool/lighttool.toml"
    extra="-DlightSdk.allowAltServerPackage=true"
fi
task=assembleDebug
[ "${INSTALL:-}" = 1 ] && task=installDebug
cd "$sdk" && ./gradlew -q ":tool:$task" -DlightSdk.toolOnly=true $extra
echo "built: $sdk/tool/build/outputs/apk/debug/tool-debug.apk"
