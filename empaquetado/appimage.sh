#!/usr/bin/env bash
# Genera el AppImage autónomo. Ver los requisitos en autonomo.sh.
set -euo pipefail
RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="$(sed -n "s/^__version__ = '\(.*\)'/\1/p" "$RAIZ/zapzap/__init__.py")"
cd "$(mktemp -d)"
bash "$RAIZ/empaquetado/autonomo.sh" AppImage
export ARCH=x86_64 OUTPATH="$RAIZ/dist" OUTNAME="WhatsDecybersec-$VERSION-x86_64.AppImage"
mkdir -p "$OUTPATH"
"${QUICK_SHARUN:-/usr/local/bin/quick-sharun}" --make-appimage
ls -lh "$OUTPATH"
