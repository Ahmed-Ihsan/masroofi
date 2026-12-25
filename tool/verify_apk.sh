#!/usr/bin/env bash
# Checks a release APK: no internet permission, the right id and target SDK,
# and support for memory pages of 16 KB.
#
#   tool/verify_apk.sh build/app/outputs/flutter-apk/app-release.apk
set -euo pipefail

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

[ $# -eq 1 ] || fail "usage: $0 <apk>"
apk=$1
[ -f "$apk" ] || fail "no such file: $apk"

sdk=${ANDROID_HOME:-$HOME/Android/Sdk}

# The newest version of a tool in the SDK that matches the pattern $1.
find_tool() {
  local found
  found=$(compgen -G "$1" | sort -V | tail -n 1) || true
  [ -x "$found" ] || fail "not in the Android SDK: $1"
  echo "$found"
}
aapt2=$(find_tool "$sdk/build-tools/*/aapt2")
zipalign=$(find_tool "$sdk/build-tools/*/zipalign")
readelf=$(find_tool "$sdk/ndk/*/toolchains/llvm/prebuilt/*/bin/llvm-readelf")

# Read before searching, so that a tool that fails is not taken for "nothing
# found".
permissions=$("$aapt2" dump permissions "$apk") || fail "aapt2 cannot read $apk"
badging=$("$aapt2" dump badging "$apk") || fail "aapt2 cannot read $apk"

if grep -q 'android\.permission\.INTERNET' <<<"$permissions"; then
  fail "the APK asks for the INTERNET permission"
fi
grep -q "^package: name='com\.msrofy\.app' " <<<"$badging" ||
  fail "the application id is not com.msrofy.app"
grep -Eq "^targetSdkVersion:'36'" <<<"$badging" ||
  fail "targetSdkVersion is not 36"

"$zipalign" -c -P 16 4 "$apk" >/dev/null ||
  fail "zipalign: libraries are not aligned to 16 KB in the APK"

dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
unzip -q "$apk" 'lib/*' -d "$dir" || fail "the APK has no libraries"
for abi in arm64-v8a x86_64; do
  libraries=$(compgen -G "$dir/lib/$abi/*.so") || fail "no libraries for $abi"
  while IFS= read -r library; do
    name=$abi/$(basename "$library")
    headers=$("$readelf" -lW "$library") || fail "cannot read $name"
    alignments=$(awk '$1 == "LOAD" { print $NF }' <<<"$headers")
    [ -n "$alignments" ] || fail "$name has no LOAD segments"
    for alignment in $alignments; do
      ((alignment >= 0x4000)) || fail "$name is aligned to $alignment only"
    done
  done <<<"$libraries"
done

echo "OK: $apk"
