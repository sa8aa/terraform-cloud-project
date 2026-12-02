#!/usr/bin/env bash
# Fonctions communes aux scripts de test.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

require_env() {
  ENVIRONMENT="${1:-}"
  case "$ENVIRONMENT" in
    dev|test|prod) ;;
    *) echo "Usage : $0 <dev|test|prod>" >&2; exit 2 ;;
  esac
  ENV_DIR="$ROOT/environments/$ENVIRONMENT"
}

tf_out() { terraform -chdir="$ENV_DIR" output -raw "$1"; }

use_region() {
  AWS_REGION="$(tf_out aws_region)"
  export AWS_REGION AWS_DEFAULT_REGION="$AWS_REGION"
}

healthy_targets() {
  aws elbv2 describe-target-health --target-group-arn "$1" \
    --query "TargetHealthDescriptions[?TargetHealth.State=='healthy'].Target.Id" --output text |
    tr '\t' '\n' | sed '/^$/d'
}
