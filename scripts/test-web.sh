#!/usr/bin/env bash
# Tests Accès Web et Répartition.
set -euo pipefail
source "$(dirname "$0")/lib.sh"
require_env "${1:-}"
count="${2:-20}"
url="$(tf_out app_url)"

echo "URL : $url"
declare -A seen
failures=0
for _ in $(seq 1 "$count"); do
  if page=$(curl -fsSL --max-time 5 "$url"); then
    id=$(echo "$page" | grep -oE 'i-[0-9a-f]{8,17}' | head -n1 || true)
    seen["${id:-inconnu}"]=$(( ${seen["${id:-inconnu}"]:-0} + 1 ))
  else
    failures=$((failures + 1))
  fi
done

for id in "${!seen[@]}"; do echo "  $id : ${seen[$id]} réponse(s)"; done
echo "Échecs : $failures / $count"

if [ "$failures" -eq 0 ] && [ "${#seen[@]}" -ge 2 ]; then
  echo "RÉUSSI : page disponible, ${#seen[@]} hôtes observés."
else
  echo "ÉCHEC"; exit 1
fi
