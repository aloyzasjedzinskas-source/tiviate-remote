#!/usr/bin/env bash
set -euo pipefail
[[ ${REMOTE_VERSION:?} =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]
apk=${1:?}
tools=${ANDROID_HOME:?}/build-tools/35.0.0
cert=c293da40303e678b0e999d3b1f2eba3ccd222f7cbc7fbe225e9ee812ed8b6935
actual=$("$tools/apksigner" verify --print-certs "$apk" | awk '/Signer #[0-9]+ certificate SHA-256 digest:/ {print $NF}')
[[ "$actual" == "$cert" ]]
badging=$("$tools/aapt" dump badging "$apk")
version_regex=${REMOTE_VERSION//./[.]}
grep -Eq "^package: name='app[.]tiviate[.]remote' versionCode='79' versionName='$version_regex'" <<<"$badging"
! grep -q '^application-debuggable' <<<"$badging"
grep -Eq "^native-code:.*'arm64-v8a'" <<<"$badging"
entries=$(unzip -Z1 "$apk")
grep -Fxq 'assets/dexopt/baseline.prof' <<<"$entries"
grep -Fxq 'assets/dexopt/baseline.profm' <<<"$entries"
if grep -Eiq '(^|/)(settings[.]preferences_pb|.*[.]keystore|.*[.]jks|.*[.]m3u8?|.*[.]db|tiviate-backup[^/]*)$' <<<"$entries"; then
  printf 'Unexpected private-data file type in APK\n' >&2
  exit 1
fi
