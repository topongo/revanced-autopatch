#!/bin/bash

for p in $(jq '. | keys[]' packages.json -r); do
  VERSION="$(jq ".\"$p\".version" packages.json -r)"
  APK="/input/$p-$VERSION.apk"
  ! [ -f "$APK" ] && APK="${APK}m"
  ! [ -f "$APK" ] && echo "error: cannot find apk for packages $p" && exit 1

  [ -f "/output/$p/$p-$VERSION.apk" ] && echo "$p version $VERSION already patched!" && continue

  mkdir -p "/output/$p"
  /scripts/autopatch.sh "$p" "$APK" "/output/$p/$p-$VERSION.apk"
done
