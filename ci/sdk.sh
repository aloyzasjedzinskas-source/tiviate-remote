#!/usr/bin/env bash
set -euo pipefail
sdk="${RUNNER_TEMP:?}/tiviate-android-sdk"
archive="$RUNNER_TEMP/android-command-line-tools.zip"
mkdir -p "$sdk/cmdline-tools"
curl -fsSL --retry 3 'https://dl.google.com/android/repository/commandlinetools-linux-13114758_latest.zip' -o "$archive"
printf '7ec965280a073311c339e571cd5de778b9975026cfcbe79f2b1cdcb1e15317ee  %s\n' "$archive" | sha256sum --check
unzip -q "$archive" -d "$sdk/cmdline-tools"
mv "$sdk/cmdline-tools/cmdline-tools" "$sdk/cmdline-tools/latest"
export ANDROID_HOME="$sdk" ANDROID_SDK_ROOT="$sdk"
sdkmanager="$sdk/cmdline-tools/latest/bin/sdkmanager"
"$sdkmanager" --licenses < <(yes) >/dev/null
"$sdkmanager" "$@"
printf 'ANDROID_HOME=%s\nANDROID_SDK_ROOT=%s\n' "$sdk" "$sdk" >> "${GITHUB_ENV:?}"
printf '%s\n' "$sdk/platform-tools" "$sdk/emulator" >> "${GITHUB_PATH:?}"
