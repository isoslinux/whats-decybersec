#!/usr/bin/env bash
# Genera dist/whats-decybersec-<versión>-1.noarch.rpm (Fedora). Usa el Qt del sistema.
set -euo pipefail
RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="$(sed -n "s/^__version__ = '\(.*\)'/\1/p" "$RAIZ/zapzap/__init__.py")"
TRABAJO="$(mktemp -d)"
trap 'rm -rf "$TRABAJO"' EXIT
rpmbuild -bb --define "_topdir $TRABAJO" --define "raiz $RAIZ" \
  --define "version_app $VERSION" --define "_build_id_links none" \
  "$RAIZ/empaquetado/whats-decybersec.spec"
mkdir -p "$RAIZ/dist"
cp "$TRABAJO"/RPMS/noarch/*.rpm "$RAIZ/dist/"
