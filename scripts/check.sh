#!/usr/bin/env bash
# Tests Format et Validation, sans accès au Cloud.
set -euo pipefail
cd "$(dirname "$0")/.."

terraform fmt -check -recursive -diff

for dir in bootstrap environments/dev environments/test environments/prod; do
  echo "== $dir"
  terraform -chdir="$dir" init -backend=false -input=false >/dev/null
  terraform -chdir="$dir" validate
done
