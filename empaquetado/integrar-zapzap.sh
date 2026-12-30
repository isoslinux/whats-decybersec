#!/usr/bin/env bash
# Integra la última versión estable de ZapZap (o la etiqueta o rama indicada).
# Sale con 0 si hay cambios nuevos, 10 si ya está al día y 1 si hay conflictos.
#
# Este repositorio usa SHA-256 y el de ZapZap SHA-1, así que git no puede traer
# su historia. La rama «base-zapzap» guarda una copia de cada versión integrada y
# sirve de base común para fusionar.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
ORIGEN=https://github.com/rafatosta/zapzap.git
MARCA=empaquetado/zapzap-version
ACTUAL="$(cat "$MARCA")"
NUEVA="${1:-$(cd / && git ls-remote --tags --refs "$ORIGEN" | sed 's|.*refs/tags/||' \
  | grep -E '^[0-9]+(\.[0-9]+)*$' | sort -V | tail -1)}"
[ -n "$NUEVA" ] || { echo "No se pudo leer la lista de versiones"; exit 1; }
if [ "$NUEVA" = "$ACTUAL" ] || { [ $# = 0 ] && \
   [ "$(printf '%s\n' "$ACTUAL" "$NUEVA" | sort -V | tail -1)" = "$ACTUAL" ]; }; then
  echo "Ya incluye ZapZap $ACTUAL"; exit 10
fi
git rev-parse -q --verify refs/heads/base-zapzap >/dev/null || git branch base-zapzap origin/base-zapzap

COPIA="$(mktemp -d)"; trap 'rm -rf "$COPIA"' EXIT
(cd / && git clone -q --depth 1 --branch "$NUEVA" "$ORIGEN" "$COPIA/codigo")
rm -rf "$COPIA/codigo/.git"
# Los flujos de GitHub de ZapZap no se integran: tendrían acceso a este
# repositorio, y GitHub no deja que un flujo suba cambios en otros.
rm -rf "$COPIA/codigo/.github/workflows"
git archive refs/heads/base-zapzap .github/workflows | tar -x -C "$COPIA/codigo"
export GIT_INDEX_FILE="$COPIA/indice"
git --work-tree="$COPIA/codigo" add -A -f .
ARBOL="$(git write-tree)"
unset GIT_INDEX_FILE
git update-ref refs/heads/base-zapzap \
  "$(git commit-tree "$ARBOL" -p refs/heads/base-zapzap -m "ZapZap $NUEVA")"

if ! git merge --no-commit --no-ff base-zapzap; then
  # Lo que esta versión borró a propósito sigue borrado aunque allí cambie.
  git status --porcelain | sed -n 's/^DU //p' | xargs -r git rm -q --
  if [ -n "$(git diff --name-only --diff-filter=U)" ]; then
    echo "Conflictos que revisar a mano:"; git diff --name-only --diff-filter=U
    exit 1
  fi
fi
echo "$NUEVA" > "$MARCA"
git add "$MARCA"
git commit -q -m "Integra ZapZap $NUEVA"
