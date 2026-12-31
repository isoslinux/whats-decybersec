#!/usr/bin/env bash
# Dependencias para construir y probar en ubuntu:26.04 o debian:testing.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq --no-install-recommends \
  python3 python3-pyqt6 python3-pyqt6.qtwebengine python3-pyqt6.qtsvg \
  qt6-wayland qt6-qpa-plugins qt6-svg-plugins libgl1-mesa-dri libegl1 pipewire \
  libspa-0.2-modules xvfb xauth dbus fonts-noto-core file binutils patchelf \
  strace wget ca-certificates git desktop-file-utils squashfs-tools zsync >/dev/null
