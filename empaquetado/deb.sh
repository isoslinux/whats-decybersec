#!/usr/bin/env bash
# Genera dist/whats-decybersec_<versión>_all.deb. Usa el Qt WebEngine del sistema.
set -euo pipefail
RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="$(sed -n "s/^__version__ = '\(.*\)'/\1/p" "$RAIZ/zapzap/__init__.py")"
ARBOL="$(mktemp -d)"
trap 'rm -rf "$ARBOL"' EXIT
chmod 755 "$ARBOL"
bash "$RAIZ/empaquetado/instalar-arbol.sh" "$ARBOL" DEB
mkdir -p "$ARBOL/DEBIAN" "$RAIZ/dist"
cat > "$ARBOL/DEBIAN/control" <<CONTROL
Package: whats-decybersec
Version: $VERSION
Section: net
Priority: optional
Architecture: all
Depends: python3 (>= 3.10), python3-pyqt6, python3-pyqt6.qtwebengine, libqt6webenginecore6 (>= 6.8), python3-pyqt6.qtsvg, qt6-wayland, qt6-qpa-plugins
Replaces: chat-limpio
Conflicts: chat-limpio
Maintainer: isoslinux <isoslinux@users.noreply.github.com>
Homepage: https://github.com/isoslinux/whats-decybersec
Description: Cliente de escritorio limpio para WhatsApp Web
 Abre WhatsApp Web en su propia ventana, sin publicidad ni avisos de donación.
 Versión modificada de ZapZap (GPL-3.0). Proyecto no afiliado a WhatsApp ni Meta.
CONTROL
dpkg-deb --root-owner-group --build "$ARBOL" "$RAIZ/dist/whats-decybersec_${VERSION}_all.deb"
