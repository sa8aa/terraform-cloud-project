#!/usr/bin/env bash
# Test Auto Scaling : augmente temporairement la capacité puis la rétablit.
set -euo pipefail
source "$(dirname "$0")/lib.sh"
require_env "${1:-}"
use_region
asg="$(tf_out autoscaling_group_name)"

query() {
  aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names "$asg" \
    --query "$1" --output text
}

initial=$(query "AutoScalingGroups[0].DesiredCapacity")
max=$(query "AutoScalingGroups[0].MaxSize")
target=$((initial + 1))
[ "$target" -le "$max" ] || { echo "Capacité déjà au maximum ($max)." >&2; exit 1; }

wait_for() {
  for _ in $(seq 1 60); do
    n=$(query "length(AutoScalingGroups[0].Instances[?LifecycleState=='InService'])")
    echo "$(date +%T)  InService=$n (attendu $1)"
    [ "$n" -eq "$1" ] && return 0
    sleep 15
  done
  return 1
}

restore() { aws autoscaling set-desired-capacity --auto-scaling-group-name "$asg" --desired-capacity "$initial"; }
trap restore EXIT

echo "Capacité $initial -> $target"
aws autoscaling set-desired-capacity --auto-scaling-group-name "$asg" --desired-capacity "$target"
wait_for "$target"
trap - EXIT

echo "Retour à $initial"
restore
wait_for "$initial"
echo "RÉUSSI : le nombre d'instances s'est adapté."
