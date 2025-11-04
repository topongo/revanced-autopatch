FROM openjdk:26-slim

RUN apt update && apt install -y curl uuid-runtime unzip jq


ARG REVANCED_VERSION=5.0.0
RUN curl -o revanced-cli.jar -JL https://github.com/ReVanced/revanced-cli/releases/download/v$REVANCED_VERSION/revanced-cli-$REVANCED_VERSION-all.jar
ARG REVANCED_PATCHES_VERSION=5.9.0
RUN curl -o patches.rvp -JL https://github.com/ReVanced/revanced-patches/releases/download/v$REVANCED_PATCHES_VERSION/patches-$REVANCED_PATCHES_VERSION.rvp
ARG APKEDITOR_VERSION=1.4.5
RUN curl -o apkeditor.jar -JL https://github.com/REAndroid/APKEditor/releases/download/V$APKEDITOR_VERSION/APKEditor-$APKEDITOR_VERSION.jar

WORKDIR /data

RUN mkdir /cache
RUN useradd -m revanced && chown revanced:revanced /data /cache -R

COPY autopatch.sh /scripts/
COPY entrypoint.sh /
RUN chmod +x /entrypoint.sh

USER revanced
WORKDIR /data

ENTRYPOINT ["/entrypoint.sh"]
