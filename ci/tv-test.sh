#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../work/source"
export ANDROID_SERIAL=emulator-5554
[[ "$(adb -s "$ANDROID_SERIAL" get-state)" == device ]]
adb install app/build/outputs/apk/debug/app-debug.apk
adb install app/build/outputs/apk/androidTest/debug/app-debug-androidTest.apk
tmp=$(mktemp)
trap 'rm -f -- "$tmp"' EXIT
# Only fixture-backed tests. Never use a connected physical device or a user backup.
for class in \
  'app.tiviate.StartOverTest#fromTheStartPlaysTheProgrammeOnAirFromTheArchiveUpToNow' \
  'app.tiviate.StartOverTest#ringDownRestartsAndRingUpReturnsToTheSameLiveChannel' \
  'app.tiviate.ArchiveTest#leftGoesToWhatAiredWhichPlaysFromTheFirstArchiveLinkTheServerKnows'; do
  adb shell pm clear app.tiviate.remote >/dev/null
  adb shell am instrument -w -r -e class "$class" \
    app.tiviate.remote.test/app.tiviate.TiviateTestRunner | tee "$tmp"
  grep -Eq '^OK \([1-9][0-9]* tests?\)' "$tmp"
  ! grep -Eq 'FAILURES!!!|INSTRUMENTATION_FAILED|Process crashed' "$tmp"
done
