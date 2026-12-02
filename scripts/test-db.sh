#!/usr/bin/env bash
# Sécurité DB : refusée depuis Internet, joignable depuis une instance applicative.
set -euo pipefail
source "$(dirname "$0")/lib.sh"
require_env "${1:-}"
use_region
host="$(tf_out db_address)"
db="$(tf_out db_identifier)"
tg="$(tf_out target_group_arn)"

public=$(aws rds describe-db-instances --db-instance-identifier "$db" \
  --query "DBInstances[0].PubliclyAccessible" --output text)
echo "PubliclyAccessible = $public"
[ "$public" = "False" ] || { echo "ÉCHEC"; exit 1; }

echo "Connexion depuis ce poste vers $host:3306 ..."
if timeout 8 bash -c "exec 3<>/dev/tcp/$host/3306" 2>/dev/null; then
  echo "ÉCHEC : la base répond depuis l'extérieur."; exit 1
fi
echo "Refusée / sans réponse : conforme."

instance=$(healthy_targets "$tg" | head -n1)
echo "Contrôle depuis l'instance $instance (SSM Run Command) ..."
cmd=$(aws ssm send-command --instance-ids "$instance" --document-name AWS-RunShellScript \
  --parameters "commands=[\"timeout 8 bash -c 'exec 3<>/dev/tcp/$host/3306' && echo OPEN\"]" \
  --query "Command.CommandId" --output text)
aws ssm wait command-executed --command-id "$cmd" --instance-id "$instance" || true
result=$(aws ssm get-command-invocation --command-id "$cmd" --instance-id "$instance" \
  --query "StandardOutputContent" --output text)
echo "Résultat : $result"
echo "$result" | grep -q OPEN && echo "RÉUSSI" || { echo "ÉCHEC"; exit 1; }
