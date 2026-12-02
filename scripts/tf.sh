#!/usr/bin/env bash
# Usage : TF_STATE_BUCKET=<bucket> scripts/tf.sh <dev|test|prod> <plan|apply|destroy>
set -euo pipefail
source "$(dirname "$0")/lib.sh"
require_env "${1:-}"
action="${2:-plan}"
: "${TF_STATE_BUCKET:?Définir TF_STATE_BUCKET (sortie state_bucket_name du bootstrap)}"

cd "$ENV_DIR"
terraform init -input=false -reconfigure -backend-config="bucket=$TF_STATE_BUCKET"
terraform validate

case "$action" in
  plan|apply)
    terraform plan -input=false -out=tfplan
    ;;
  destroy)
    terraform plan -destroy -input=false -out=tfplan
    ;;
  *) echo "Action inconnue : $action" >&2; exit 2 ;;
esac

terraform show -no-color tfplan > plan.txt
echo "Plan lisible : $ENV_DIR/plan.txt"

if [ "$action" != "plan" ]; then
  read -r -p "Retaper '$ENVIRONMENT' pour confirmer $action : " answer
  [ "$answer" = "$ENVIRONMENT" ] || { echo "Annulé."; exit 1; }
  terraform apply -input=false tfplan
fi
