#!/usr/bin/env bash
# Test de panne : arrête une instance et mesure la continuité de service.
set -euo pipefail
source "$(dirname "$0")/lib.sh"
require_env "${1:-}"
use_region
url="$(tf_out app_url)"
tg="$(tf_out target_group_arn)"

mapfile -t before < <(healthy_targets "$tg")
initial=${#before[@]}
[ "$initial" -ge 2 ] || { echo "Il faut au moins 2 cibles saines (actuel : $initial)." >&2; exit 1; }
victim="${before[0]}"

echo "Cibles saines : ${before[*]}"
read -r -p "Arrêter l'instance $victim ? (oui/non) " answer
[ "$answer" = "oui" ] || exit 1

aws ec2 stop-instances --instance-ids "$victim" >/dev/null
start=$(date +%s)
total=0; failed=0; recovered=0

while [ $(( $(date +%s) - start )) -lt 900 ]; do
  total=$((total + 1))
  curl -fsSL --max-time 5 -o /dev/null "$url" || failed=$((failed + 1))

  if [ $((total % 10)) -eq 0 ]; then
    mapfile -t now < <(healthy_targets "$tg")
    echo "$(date +%T)  requêtes=$total échecs=$failed saines=${#now[@]}"
    if [ "${#now[@]}" -ge "$initial" ] && ! printf '%s\n' "${now[@]}" | grep -qx "$victim"; then
      recovered=1
      echo "Capacité rétablie : ${now[*]}"
      break
    fi
  fi
  sleep 1
done

duration=$(( $(date +%s) - start ))
echo "Durée : ${duration}s - requêtes : $total - échecs : $failed"
if [ "$recovered" -eq 1 ] && [ $((failed * 100)) -le $((total * 5)) ]; then
  echo "RÉUSSI : service maintenu (échecs <= 5 %) et instance remplacée."
else
  echo "ÉCHEC"; exit 1
fi
