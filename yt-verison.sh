#!/bin/zsh

last=
t=
curl https://raw.githubusercontent.com/ReVanced/revanced-patches/refs/heads/main/patches/src/main/kotlin/app/revanced/patches/youtube/misc/spoof/SpoofVideoStreamsPatch.kt | \
  while read p; do 
    if echo $p | grep -q 'com.google.android.youtube'; then 
      t=true
    fi

    echo "==> t=$t"
    if [ -n "$t" ]; then 
      if echo $p | grep -q '),'; then
        echo "https://duckduckgo.com/?q=com.google.android.youtube%20apk%20version%20$(echo $last | sed -E 's/",?//g')%20arm64-v8a"
        exit
      fi
      last=$(echo $p | sed -E 's/\s+//')
    fi
  done

