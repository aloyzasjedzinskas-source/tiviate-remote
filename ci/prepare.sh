#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
[[ ${GITHUB_REPOSITORY:?} =~ ^[A-Za-z0-9-]+/[A-Za-z0-9_.-]+$ ]]
[[ ${OFFICIAL_TAG:?} =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]
revision=${REMOTE_VERSION##*.}
[[ ${REMOTE_VERSION:?} == "${OFFICIAL_TAG#v}.$revision" ]]
[[ "$revision" =~ ^[2-9]$|^[1-9][0-9]{1,3}$ ]]
mkdir -p work dist
git clone --quiet --depth 1 --branch "$OFFICIAL_TAG" -- https://github.com/Amitk2108/tiviate.git work/source
cd work/source
git apply --index --check "$root/tiviate-remote.patch"
git apply --index "$root/tiviate-remote.patch"

schema_dir=app/schemas/app.tiviate.data.db.TiviateDatabase
schema=$(find "$schema_dir" -maxdepth 1 -name '*.json' -printf '%f\n' | sort -V | tail -1)
[[ "$schema" == 13.json ]]
expected_schema=96c3250d63758f5b87630e5d9308216d0df5597ff3ba375f1911a8023baa50ee
schema_hash() { tr -d '\r' < "$schema_dir/$schema" | sha256sum | cut -d' ' -f1; }
[[ "$(schema_hash)" == "$expected_schema" ]]
# Archive only tracked public upstream files and the explicitly reviewed index changes.
test -s LICENSE
grep -Fq "Modification notice (" NOTICE
grep -Fq "https://github.com/Amitk2108/tiviate" NOTICE
tree=$(git write-tree)
git archive --format=tar.gz --prefix="Tiviate-Remote-$REMOTE_VERSION/" "$tree" > "$root/dist/source.tar.gz"
git rev-parse HEAD > "$root/dist/upstream-commit.txt"

export GRADLE_OPTS="${GRADLE_OPTS:-} -Dorg.gradle.daemon=false"
export JAVA_TOOL_OPTIONS="${JAVA_TOOL_OPTIONS:-} -Drobolectric.dependency.repo.url=https://maven-central.storage-download.googleapis.com/maven2"
args=(-PremoteBuild "-PremoteRepository=$GITHUB_REPOSITORY" "-PremoteRevision=$revision" --console=plain)
bash gradlew "${args[@]}" :core:test :app:testReleaseUnitTest \
  --tests app.tiviate.data.SettingsTest --tests 'app.tiviate.data.update.*' \
  :app:assembleRelease :app:assembleDebug :app:assembleDebugAndroidTest
cp app/build/outputs/apk/debug/app-debug.apk "$root/work/fixture-current.apk"
cp app/build/outputs/apk/androidTest/debug/app-debug-androidTest.apk "$root/work/fixture-tests.apk"
bash gradlew -PremoteBuild "-PremoteRepository=$GITHUB_REPOSITORY" -PremoteRevision=1 --console=plain :app:assembleDebug
cp app/build/outputs/apk/debug/app-debug.apk "$root/work/fixture-previous.apk"
[[ "$(schema_hash)" == "$expected_schema" ]]
test "$(find "$schema_dir" -maxdepth 1 -name '*.json' -printf '%f\n' | sort -V | tail -1)" = 13.json
git diff --quiet
cp app/build/outputs/apk/release/app-release-unsigned.apk "$root/dist/unsigned.apk"
