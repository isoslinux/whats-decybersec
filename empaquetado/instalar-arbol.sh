#!/usr/bin/env bash
# Copia la aplicación, el lanzador y el icono en el árbol DESTINO (/ o un .deb).
set -euo pipefail
RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DESTINO="${1:?uso: instalar-arbol.sh <destino> <paquete>}"
PAQUETE="${2:?uso: instalar-arbol.sh <destino> <paquete>}"
ID=io.github.isoslinux.ChatLimpio

mkdir -p "$DESTINO/usr/share/chat-limpio"
cp -a "$RAIZ/zapzap" "$DESTINO/usr/share/chat-limpio/"
find "$DESTINO/usr/share/chat-limpio" -name __pycache__ -prune -exec rm -rf {} +
(cd "$DESTINO/usr/share/chat-limpio" && \
  GITHUB_REPOSITORY="${GITHUB_REPOSITORY:-isoslinux/chat-limpio}" \
  bash "$RAIZ/.github/packaging/common/build-info.sh" "$PAQUETE")
install -Dm644 "$RAIZ/empaquetado/chat-limpio.desktop" "$DESTINO/usr/share/applications/$ID.desktop"
install -Dm644 "$RAIZ/share/icons/$ID.svg" "$DESTINO/usr/share/icons/hicolor/scalable/apps/$ID.svg"
install -Dm644 "$RAIZ/LICENSE" "$DESTINO/usr/share/doc/chat-limpio/copyright"
install -d "$DESTINO/usr/bin"
cat > "$DESTINO/usr/bin/chat-limpio" <<'LANZADOR'
#!/usr/bin/python3
import os
import sys

# En el AppImage, APPDIR es la raíz; instalado, se parte de este archivo.
RAIZ = os.environ.get("APPDIR") if os.environ.get("SHARUN_DIR") else None
if RAIZ:
    sys.path.append(
        os.path.join(RAIZ, "lib", "python%d.%d" % sys.version_info[:2],
                     "site-packages")
    )
else:
    RAIZ = os.path.dirname(os.path.dirname(os.path.realpath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "share", "chat-limpio"))

from zapzap.__main__ import main

sys.exit(main())
LANZADOR
chmod 755 "$DESTINO/usr/bin/chat-limpio"
