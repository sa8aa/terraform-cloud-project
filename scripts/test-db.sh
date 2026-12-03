#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$0")/lib.sh"

echo "=== DATABASE SECURITY TEST ==="

require_env "${1:-}"
use_region

host="$(tf_out db_address)"
db="$(tf_out db_identifier)"
tg="$(tf_out target_group_arn)"

echo "[1] Checking RDS accessibility..."

public=$(aws rds describe-db-instances \
  --db-instance-identifier "$db" \
  --query "DBInstances[0].PubliclyAccessible" \
  --output text)

echo "PubliclyAccessible = $public"

if [ "$public" != "False" ]; then
  echo "FAILED: Database is publicly accessible"
  exit 1
fi

echo "[2] Testing connection from your computer..."

if timeout 8 bash -c "exec 3<>/dev/tcp/$host/3306" 2>/dev/null; then
  echo "FAILED: External connection allowed"
  exit 1
else
  echo "PASSED: External connection refused"
fi

echo "[3] Finding a healthy EC2 instance..."

instance=$(healthy_targets "$tg" | head -n1)

echo "Instance: $instance"

echo "[4] Testing private database connectivity through SSM..."

cmd=$(aws ssm send-command \
  --instance-ids "$instance" \
  --document-name AWS-RunShellScript \
  --parameters "commands=[\"timeout 8 bash -c 'exec 3<>/dev/tcp/$host/3306' && echo OPEN\"]" \
  --query "Command.CommandId" \
  --output text)

aws ssm wait command-executed \
  --command-id "$cmd" \
  --instance-id "$instance" || true

result=$(aws ssm get-command-invocation \
  --command-id "$cmd" \
  --instance-id "$instance" \
  --query "StandardOutputContent" \
  --output text)

echo "Result: $result"

if echo "$result" | grep -q OPEN; then
  echo "SUCCESS: Database security test passed"
else
  echo "FAILED: EC2 cannot connect to database"
  exit 1
fi
