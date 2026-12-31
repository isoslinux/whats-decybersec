#!/usr/bin/env bash
# Genera dist/whats-decybersec_<versión>_amd64.deb para Debian 13 o posterior.
# Lleva su propio motor web, porque Debian no da parches de seguridad al suyo.
# Ver los requisitos en autonomo.sh.
set -euo pipefail
RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="$(sed -n "s/^__version__ = '\(.*\)'/\1/p" "$RAIZ/zapzap/__init__.py")"
TRABAJO="$(mktemp -d)"
trap 'rm -rf "$TRABAJO"' EXIT
cd "$TRABAJO"
bash "$RAIZ/empaquetado/autonomo.sh" DEB
MOTOR="$(dpkg-query -W -f '${Version}' libqt6webenginecore6 | sed 's/+b[0-9]*$//')"
# La versión incluye el motor para que apt vea como actualización un paquete que
# solo cambia eso. El nombre del archivo no, para que sustituya al publicado.
VERSION_DEB="$VERSION+motor$(tr -c '0-9A-Za-z.\n' . <<< "$MOTOR")"

ARBOL="$TRABAJO/arbol"
OPT="$ARBOL/opt/whats-decybersec"
ID=io.github.isoslinux.WhatsDecybersec
mkdir -p "$ARBOL/DEBIAN" "$ARBOL/opt" "$ARBOL/usr/bin" "$RAIZ/dist"
mv AppDir "$OPT"

# quick-sharun cambia /usr/bin, /usr/lib y /usr/share por enlaces en /tmp de
# nombre fijo, que otro usuario del equipo podría preparar para que se carguen
# bibliotecas suyas. Aquí se usan enlaces en /opt, donde solo escribe root. Las
# rutas miden lo mismo porque se sustituyen dentro de binarios.
GANCHO="$OPT/bin/01-path-mapping-hardcoded.hook"
if [ -e "$GANCHO" ]; then
  for par in bin:/opt/wdb lib:/opt/wdl share:/opt/wdshr; do
    dir="${par%%:*}" nuevo="${par#*:}"
    nombre="$(sed -n "s/^_tmp_$dir=\"*\([A-Za-z0-9]*\)\"*$/\1/p" "$GANCHO")"
    [ -n "$nombre" ] || continue
    viejo="/tmp/$nombre"
    [ "${#viejo}" = "${#nuevo}" ]
    grep -rlaF --null "$viejo" "$OPT" | xargs -0r sed -i "s|$viejo|$nuevo|g"
    ln -s "whats-decybersec/$dir" "$ARBOL$nuevo"
  done
  rm "$GANCHO"
fi

# Licencias y versiones exactas de lo que se incluye de Debian.
mkdir -p "$OPT/share/licencias"
dpkg-query -W -f '${Package} ${Version} (${source:Package} ${source:Version})\n' \
  > "$OPT/share/licencias/VERSIONES"
for copia in /usr/share/doc/*/copyright; do
  paquete="$(basename "$(dirname "$copia")")"
  cp -L "$copia" "$OPT/share/licencias/$paquete"
done
chmod -R u=rwX,go=rX "$ARBOL"
ln -s /opt/whats-decybersec/AppRun "$ARBOL/usr/bin/whats-decybersec"
install -Dm644 "$RAIZ/empaquetado/whats-decybersec.desktop" "$ARBOL/usr/share/applications/$ID.desktop"
install -Dm644 "$RAIZ/share/icons/$ID.svg" "$ARBOL/usr/share/icons/hicolor/scalable/apps/$ID.svg"
install -Dm644 "$RAIZ/LICENSE" "$ARBOL/usr/share/doc/whats-decybersec/copyright"
cat > "$ARBOL/DEBIAN/control" <<CONTROL
Package: whats-decybersec
Version: $VERSION_DEB
Section: net
Priority: optional
Architecture: amd64
Installed-Size: $(du -sk --exclude=DEBIAN "$ARBOL" | cut -f1)
Recommends: xdg-utils, xdg-desktop-portal
Replaces: chat-limpio
Conflicts: chat-limpio
Maintainer: isoslinux <isoslinux@users.noreply.github.com>
Homepage: https://github.com/isoslinux/whats-decybersec
Description: Cliente de escritorio limpio para WhatsApp Web
 Abre WhatsApp Web en su propia ventana, sin publicidad ni avisos de donación.
 Versión modificada de ZapZap (GPL-3.0). Proyecto no afiliado a WhatsApp ni Meta.
 .
 Incluye su propio Qt WebEngine ($MOTOR), que se actualiza con este paquete.
CONTROL
dpkg-deb --root-owner-group -Zxz --build "$ARBOL" "$RAIZ/dist/whats-decybersec_${VERSION}_amd64.deb"
# avisar-motor.sh lo compara cada día con el de Debian.
echo "$MOTOR" > "$RAIZ/dist/motor-debian.txt"
