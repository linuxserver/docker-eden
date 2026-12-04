# syntax=docker/dockerfile:1

FROM ghcr.io/linuxserver/baseimage-selkies:debiantrixie

# set version label
ARG BUILD_DATE
ARG VERSION
ARG EDEN_VERSION
LABEL build_version="Linuxserver.io version:- ${VERSION} Build-date:- ${BUILD_DATE}"
LABEL maintainer="thelamer"

ENV TITLE=Eden \
    PIXELFLUX_WAYLAND=true

RUN \
  echo "**** add icon ****" && \
  curl -o \
    /usr/share/selkies/www/icon.png \
    https://raw.githubusercontent.com/linuxserver/docker-templates/master/linuxserver.io/img/eden-logo.png && \
  echo "**** install eden ****" && \
  if [ -z ${EDEN_VERSION+x} ]; then \
    EDEN_VERSION=$(curl -sX GET "https://git.eden-emu.dev/api/v1/repos/eden-emu/eden/releases/latest" \
    | jq -r '.tag_name'); \
  fi && \
  EDEN_URL=$(curl -sX GET "https://git.eden-emu.dev/api/v1/repos/eden-emu/eden/releases/tags/${EDEN_VERSION}" \
    | jq -er '.assets[] | select(.name | test("^Eden-Linux-.*-amd64-clang-pgo\\.AppImage$")) | .browser_download_url') && \
  mkdir /tmp/eden && \
  curl -fo \
    /tmp/eden/eden.app -L \
    "${EDEN_URL}" && \
  cd /tmp/eden && \
  chmod +x eden.app && \
  ./eden.app --appimage-extract && \
  mv \
    AppDir \
    /opt/eden && \
  rm -f \
    /opt/eden/shared/lib/libudev.so* && \
  find /opt/eden -type d -exec chmod go+rx {} + && \
  printf '#!/bin/sh\n# sharun drops LD_PRELOAD unless told to keep it, and the Selkies gamepad interposer rides it\nSHARUN_ALLOW_LD_PRELOAD=1 exec /opt/eden/bin/eden "$@"\n' \
    > /usr/bin/eden && \
  chmod +x \
    /usr/bin/eden && \
  mkdir -p /usr/share/icons/hicolor/scalable/apps && \
  ln -s \
    /opt/eden/dev.eden_emu.eden.svg \
    /usr/share/icons/hicolor/scalable/apps/dev.eden_emu.eden.svg && \
  echo "**** cleanup ****" && \
  printf \
    "Linuxserver.io version: ${VERSION}\nBuild-date: ${BUILD_DATE}" \
    > /build_version && \
  apt-get autoclean && \
  rm -rf \
    /config/.cache \
    /var/lib/apt/lists/* \
    /var/tmp/* \
    /tmp/*

# add local files
COPY root/ /

# ports and volumes
VOLUME /config
EXPOSE 3001
