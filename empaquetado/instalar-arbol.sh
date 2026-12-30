#!/usr/bin/env bash
# Copia la aplicación, el lanzador y el icono en el árbol DESTINO (/ o un .deb).
set -euo pipefail
RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DESTINO="${1:?uso: instalar-arbol.sh <destino> <paquete>}"
PAQUETE="${2:?uso: instalar-arbol.sh <destino> <paquete>}"
ID=io.github.isoslinux.WhatsDecybersec

mkdir -p "$DESTINO/usr/share/whats-decybersec"
cp -a "$RAIZ/zapzap" "$DESTINO/usr/share/whats-decybersec/"
find "$DESTINO/usr/share/whats-decybersec" -name __pycache__ -prune -exec rm -rf {} +
(cd "$DESTINO/usr/share/whats-decybersec" && \
  GITHUB_REPOSITORY="${GITHUB_REPOSITORY:-isoslinux/whats-decybersec}" \
  bash "$RAIZ/.github/packaging/common/build-info.sh" "$PAQUETE")
install -Dm644 "$RAIZ/empaquetado/whats-decybersec.desktop" "$DESTINO/usr/share/applications/$ID.desktop"
install -Dm644 "$RAIZ/share/icons/$ID.svg" "$DESTINO/usr/share/icons/hicolor/scalable/apps/$ID.svg"
install -Dm644 "$RAIZ/LICENSE" "$DESTINO/usr/share/doc/whats-decybersec/copyright"
install -d "$DESTINO/usr/bin"
cat > "$DESTINO/usr/bin/whats-decybersec" <<'LANZADOR'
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
sys.path.insert(0, os.path.join(RAIZ, "share", "whats-decybersec"))

from zapzap.__main__ import main

sys.exit(main())
LANZADOR
chmod 755 "$DESTINO/usr/bin/whats-decybersec"
