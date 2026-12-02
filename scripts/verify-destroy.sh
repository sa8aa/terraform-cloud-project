#!/usr/bin/env bash
# Après destroy : vérifie que l'état est vide et qu'aucune ressource facturable ne reste.
set -euo pipefail
source "$(dirname "$0")/lib.sh"
require_env "${1:-}"
export AWS_REGION="${AWS_REGION:-us-east-1}" AWS_DEFAULT_REGION="${AWS_REGION:-us-east-1}"
project="${PROJECT_NAME:-cloud5}"
filters=("Name=tag:Project,Values=$project" "Name=tag:Environment,Values=$ENVIRONMENT")

echo "Ressources restantes dans l'état Terraform :"
terraform -chdir="$ENV_DIR" state list || true

echo "Instances EC2 :"
aws ec2 describe-instances --filters "${filters[@]}" \
  "Name=instance-state-name,Values=pending,running,stopping,stopped" \
  --query "Reservations[].Instances[].InstanceId" --output text
echo "NAT Gateways :"
aws ec2 describe-nat-gateways --filter "${filters[@]}" "Name=state,Values=pending,available" \
  --query "NatGateways[].NatGatewayId" --output text
echo "Elastic IP :"
aws ec2 describe-addresses --filters "${filters[@]}" --query "Addresses[].PublicIp" --output text
echo "Load Balancers :"
aws elbv2 describe-load-balancers \
  --query "LoadBalancers[?LoadBalancerName=='$project-$ENVIRONMENT-alb'].LoadBalancerName" --output text
echo "Bases RDS et snapshots manuels :"
aws rds describe-db-instances \
  --query "DBInstances[?DBInstanceIdentifier=='$project-$ENVIRONMENT-db'].DBInstanceIdentifier" --output text
aws rds describe-db-snapshots --snapshot-type manual \
  --query "DBSnapshots[?starts_with(DBSnapshotIdentifier, '$project-$ENVIRONMENT')].DBSnapshotIdentifier" --output text
echo "Bucket de données :"
account=$(aws sts get-caller-identity --query Account --output text)
aws s3api head-bucket --bucket "$project-$ENVIRONMENT-data-$account" 2>/dev/null && echo "$project-$ENVIRONMENT-data-$account (existe encore)" || true
echo "Chaque liste doit être vide."
