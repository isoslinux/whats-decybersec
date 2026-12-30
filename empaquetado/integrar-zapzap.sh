#!/usr/bin/env bash
# Integra la última versión estable de ZapZap (o la referencia indicada).
# Sale con 0 si hay cambios nuevos, 10 si ya está al día y 1 si hay conflictos.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
git fetch -q https://github.com/rafatosta/zapzap.git 'refs/tags/*:refs/zapzap/*'
REF="${1:-refs/zapzap/$(git for-each-ref --format='%(refname:lstrip=2)' refs/zapzap \
  | grep -E '^[0-9]+(\.[0-9]+)*$' | sort -V | tail -1)}"
if git merge-base --is-ancestor "$REF" HEAD; then
  echo "Ya incluye $REF"; exit 10
fi
if ! git merge --no-edit -m "Integra ZapZap ${REF##*/}" "$REF"; then
  # Lo que esta versión borró a propósito sigue borrado aunque allí cambie.
  git status --porcelain | sed -n 's/^DU //p' | xargs -r git rm -q --
  if [ -n "$(git diff --name-only --diff-filter=U)" ]; then
    echo "Conflictos que revisar a mano:"; git diff --name-only --diff-filter=U
    exit 1
  fi
  git commit -q --no-edit
fi
