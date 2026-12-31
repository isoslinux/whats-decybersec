#!/usr/bin/env bash
# Compara el motor web del .deb publicado con el de Debian en pruebas. Si hay uno
# más reciente, avisa con una incidencia; no publica nada. Al ponerse al día,
# cierra el aviso. Necesita docker, dpkg y gh con GH_TOKEN y GH_REPO.
set -euo pipefail
PREFIJO="Motor web nuevo para Debian:"
VALIDA='^[0-9][0-9A-Za-z.+~-]*$'

nuevo="$(docker run --rm debian:testing-slim sh -c \
  "apt-get update -qq >&2 && apt-cache show --no-all-versions libqt6webenginecore6" \
  | sed -n 's/^Version: //p' | sed 's/+b[0-9]*$//')"
[[ "$nuevo" =~ $VALIDA ]] || { echo "Versión de Debian inesperada: $nuevo"; exit 1; }

publicado=0
if gh release view --json assets --jq '.assets[].name' | grep -qx motor-debian.txt; then
  publicado="$(gh release download --pattern motor-debian.txt --output -)"
  [[ "$publicado" =~ $VALIDA ]] || { echo "motor-debian.txt no es válido"; exit 1; }
fi
echo "Publicado: $publicado. Debian en pruebas: $nuevo."

titulo="$PREFIJO $nuevo"
abiertas="$(gh issue list --state open --limit 200 --json number,title,author \
  --jq '.[] | select(.author.is_bot) | "\(.number) \(.title)"')"
pendiente=no
dpkg --compare-versions "$nuevo" gt "$publicado" && pendiente=si
while read -r numero texto; do
  [[ "$texto" == "$PREFIJO"* ]] || continue
  if [ "$pendiente" = si ] && [ "$texto" = "$titulo" ]; then
    echo "Ya avisado en la incidencia $numero"; pendiente=avisado; continue
  fi
  gh issue close "$numero" --comment "Este aviso ya no hace falta: el .deb publicado lleva $publicado y Debian en pruebas ofrece $nuevo."
done <<< "$abiertas"
[ "$pendiente" = si ] || exit 0

flujo="$GITHUB_SERVER_URL/$GH_REPO/actions/workflows/whats-decybersec.yml"
gh issue create --title "$titulo" --assignee "${GH_REPO%%/*}" --body-file - <<CUERPO
Debian en pruebas tiene un motor web (Qt WebEngine) más reciente que el del \`.deb\` publicado. Suele traer parches de seguridad.

- Publicado: \`$publicado\`
- Disponible: \`$nuevo\`

Para publicarlo, abre [este flujo]($flujo), pulsa **Run workflow** y deja la rama \`main\`. Se construyen y publican de nuevo los paquetes con el código actual. Si no haces nada, no se publica nada.

Después hay que instalar el \`.deb\` nuevo. Este aviso se cierra solo al día siguiente.
CUERPO
