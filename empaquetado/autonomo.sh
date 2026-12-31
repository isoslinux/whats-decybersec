#!/usr/bin/env bash
# Prepara en ./AppDir la aplicación con su propio Python, Qt WebEngine y
# bibliotecas. Ejecutar como root en un contenedor debian:testing: su motor web
# recibe los parches de seguridad de Chromium e incluye los códecs de vídeo, que
# faltan en PyPI. Lo usan appimage.sh y deb.sh, desde un directorio vacío.
set -euo pipefail
RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PAQUETE="${1:?uso: autonomo.sh <paquete>}"
QUICK_SHARUN="${QUICK_SHARUN:-/usr/local/bin/quick-sharun}"
LIB=/usr/lib/x86_64-linux-gnu
# Versión mínima del motor: no construir con uno sin parches.
MOTOR_MINIMO=6.140
MOTOR="$(dpkg-query -W -f '${Version}' libqt6webenginecore6)"
dpkg --compare-versions "$MOTOR" ge "$MOTOR_MINIMO" || {
  echo "Qt WebEngine $MOTOR es demasiado antiguo; hace falta $MOTOR_MINIMO"; exit 1; }

# Al subir de versión, revisar el script y cambiar las dos líneas a la vez. El
# propio script comprueba el SHA-256 de lo que descarga.
QUICK_SHARUN_COMMIT=441fd2fb3b2b330e9b21ac7f0d380716337e5d44
QUICK_SHARUN_SHA256=ed20825d55e1521d7e353a364603dbc70dc762ef205b614de328f4fe595ce31d
[ -e "$QUICK_SHARUN" ] || wget -qO "$QUICK_SHARUN" \
  "https://raw.githubusercontent.com/pkgforge-dev/Anylinux-AppImages/$QUICK_SHARUN_COMMIT/useful-tools/quick-sharun.sh"
echo "$QUICK_SHARUN_SHA256  $QUICK_SHARUN" | sha256sum --check
chmod +x "$QUICK_SHARUN"
bash "$RAIZ/empaquetado/instalar-arbol.sh" / "$PAQUETE"

export ARCH=x86_64
export DESKTOP=/usr/share/applications/io.github.isoslinux.WhatsDecybersec.desktop
export ICON=/usr/share/icons/hicolor/scalable/apps/io.github.isoslinux.WhatsDecybersec.svg
export DEPLOY_OPENGL=1 DEPLOY_VULKAN=0 DEPLOY_PIPEWIRE=1 DEPLOY_PYTHON=1
# Mesa de Debian depende de LLVM: el AppImage pesa más, pero no falta nada.
export I_WANT_FAT_APPIMAGE=1
export DEPLOY_QT=1 QT_DIR=qt6 DEPLOY_QT_WEB_ENGINE=1
# quick-sharun espera un Python como el de Arch: biblioteca y PyQt6 juntos en
# el directorio de bibliotecas. En Debian están en otros dos sitios.
PY="python$(python3 -c 'import sys; print("%d.%d" % sys.version_info[:2])')"
rm -rf "${LIB:?}/$PY"
cp -aL "/usr/lib/$PY" "$LIB/$PY"
mkdir -p "$LIB/$PY/site-packages"
cp -a /usr/lib/python3/dist-packages/PyQt6 "$LIB/$PY/site-packages/"

"$QUICK_SHARUN" /usr/bin/whats-decybersec /usr/lib/qt6/libexec/QtWebEngineProcess \
  $LIB/libQt6Network.so* $LIB/libQt6Widgets.so* $LIB/libQt6PrintSupport.so* \
  $LIB/libQt6WebEngineWidgets.so* $LIB/libQt6WebEngineCore.so*
mkdir -p AppDir/share
cp -a /usr/share/whats-decybersec AppDir/share/
# Este Qt no busca sus datos donde los deja quick-sharun (igual que en ZapZap).
test -x AppDir/bin/QtWebEngineProcess
test -s AppDir/lib/qt6/resources/qtwebengine_resources.pak
cat >> AppDir/.env <<'ENTORNO'
QTWEBENGINE_RESOURCES_PATH=${SHARUN_DIR}/lib/qt6/resources
QTWEBENGINE_LOCALES_PATH=${SHARUN_DIR}/lib/qt6/translations/qtwebengine_locales
QTWEBENGINEPROCESS_PATH=${SHARUN_DIR}/bin/QtWebEngineProcess
ENTORNO
