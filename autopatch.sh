#!/bin/bash
set -e

package=$1
input=$2
output=$3

[ -z "$KEYSTORE_PASSWORD" ] && \
  ! [ -z "$KEYSTORE_PASSWORD_FILE" ] && \
  [ -f "$KEYSTORE_PASSWORD_FILE" ] && \
  KEYSTORE_PASSWORD="$(cat $KEYSTORE_PASSWORD_FILE)"

[ -z "$KEYSTORE_REVANCED_PASSWORD" ] && \
  ! [ -z "$KEYSTORE_REVANCED_PASSWORD_FILE" ] && \
  [ -f "$KEYSTORE_REVANCED_PASSWORD_FILE" ] && \
  KEYSTORE_REVANCED_PASSWORD="$(cat $KEYSTORE_REVANCED_PASSWORD_FILE)"

function help() {
  echo "Usage:"
  echo "./autopatch <package-id> <input-apk> <output-apk>"
  echo
}

[ -z "$package" ] && help && exit 1
[ -z "$input" ] && help && exit 1
[ -z "$output" ] && help && exit 1
! [ -f "/keystore" ] && echo "Keystore file doens't exists. (Should be at /keystore)" && exit 2
[ -z "$KEYSTORE_PASSWORD" ] && echo Keystore password not set && exit 2
[ -z "$KEYSTORE_REVANCED_PASSWORD" ] && echo Keystore password IS set, but keystore\'s revanced password isn\'t && exit 2
[ -z "$KEYSTORE_ENTRY_ALIAS" ] && echo Keystore entry alias is not set && exit 2
if [ -z "$REVANCED_SELECTED_PATCHES" ] || ! [ -f "$REVANCED_SELECTED_PATCHES" ]; then
  echo "Revanced patches JSON file is not set is missing"
  exit 2
fi


TMPDIR="/cache/$package/"
APK_MERGED="$TMPDIR/package.apk"

if [ -f "$APK_MERGED" ]; then
  echo APK already merged
else
  echo "Extrating APK bundle to $TMPDIR/split..."
  mkdir -p "$TMPDIR/split"
  unzip -o "$input" -d "$TMPDIR/split"

  if ! ls "$TMPDIR/split/" | grep 'apk'; then
    echo APK is not a bundle! Remove split data and proceed
    rm -r "$TMPDIR/split/"
    cp "$input" "$APK_MERGED"
  else
    echo Extracted APK files:
    ls $TMPDIR/split/*.apk

    echo Running APKEditor to merge split file...
    java -jar /apkeditor.jar merge -i "$TMPDIR/split" -o "$APK_MERGED"
  fi
fi

echo Merged APK: $(ls "$APK_MERGED")

echo Patching APK with revanced-cli

cat "$REVANCED_SELECTED_PATCHES" | \
  jq ".\"$package\".[]" --raw-output0 | \
  sed --null-data -E 's/(.*)/--enable\x0\1/' | \
  xargs --null java -jar \
  /revanced-cli.jar patch \
    --keystore="/keystore" \
    --keystore-password="$KEYSTORE_PASSWORD" \
    --keystore-entry-alias="$KEYSTORE_ENTRY_ALIAS" \
    --keystore-entry-password="$KEYSTORE_REVANCED_PASSWORD" \
    --patches=/patches.rvp \
    --temporary-files-path="$TMPDIR/revanced" \
    "$APK_MERGED" \
    -o "$output"

