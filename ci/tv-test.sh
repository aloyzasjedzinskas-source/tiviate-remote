#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../work/source"
export ANDROID_SERIAL=emulator-5554
[[ "$(adb -s "$ANDROID_SERIAL" get-state)" == device ]]
adb install -t ../fixture-previous.apk
adb install -t ../fixture-tests.apk
tmp=$(mktemp)
trap 'rm -f -- "$tmp"' EXIT
run_test() {
  adb shell am instrument -w -r -e class "$1" \
    app.tiviate.remote.test/app.tiviate.TiviateTestRunner | tee "$tmp"
  grep -Eq '^OK \([1-9][0-9]* tests?\)' "$tmp"
  ! grep -Eq 'FAILURES!!!|INSTRUMENTATION_FAILED|Process crashed' "$tmp"
}
# The older fixture APK is replaced in place. Both test launches use the same test-only key.
run_test 'app.tiviate.RemoteUpgradeTest#writeFixture'
adb install -r -t ../fixture-current.apk
run_test 'app.tiviate.RemoteUpgradeTest#readFixture'
# Only fixture-backed tests. Never use a connected physical device or a user backup.
for class in \
  'app.tiviate.StartOverTest#fromTheStartPlaysTheProgrammeOnAirFromTheArchiveUpToNow' \
  'app.tiviate.StartOverTest#ringDownRestartsAndRingUpReturnsToTheSameLiveChannel' \
  'app.tiviate.ArchiveTest#leftGoesToWhatAiredWhichPlaysFromTheFirstArchiveLinkTheServerKnows' \
  'app.tiviate.DrmPlaybackTest#aClearKeyChannelPlaysWithTheKeysFromThePlaylist' \
  'app.tiviate.DrmPlaybackTest#aWrongKeySaysTheProtectionCouldNotBeUnlocked'; do
  adb shell pm clear app.tiviate.remote >/dev/null
  run_test "$class"
done
