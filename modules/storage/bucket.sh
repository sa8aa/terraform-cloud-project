#!/usr/bin/env bash
# Crée ou supprime le bucket de données (mode Learner Lab, voir main.tf).
# Usage : bucket.sh create <bucket> <region>   (variable TAGGING optionnelle : JSON des tags)
#         bucket.sh delete <bucket> <region> <force:true|false>
set -euo pipefail
action="${1:?action}"; bucket="${2:?bucket}"; region="${3:-us-east-1}"; force="${4:-false}"
export AWS_DEFAULT_REGION="$region" AWS_REGION="$region"

case "$action" in
  create)
    if aws s3api head-bucket --bucket "$bucket" 2>/dev/null; then
      echo "Bucket $bucket existe déjà."
    elif [ "$region" = "us-east-1" ]; then
      aws s3api create-bucket --bucket "$bucket"
    else
      aws s3api create-bucket --bucket "$bucket" --create-bucket-configuration "LocationConstraint=$region"
    fi
    aws s3api wait bucket-exists --bucket "$bucket"
    if [ -n "${TAGGING:-}" ]; then aws s3api put-bucket-tagging --bucket "$bucket" --tagging "$TAGGING"; fi
    ;;
  delete)
    aws s3api head-bucket --bucket "$bucket" 2>/dev/null || { echo "Bucket absent."; exit 0; }
    if [ "$force" = "true" ]; then
      for kind in Versions DeleteMarkers; do
        while :; do
          ids=$(aws s3api list-object-versions --bucket "$bucket" \
            --query "${kind}[0:500].{Key:Key,VersionId:VersionId}" --output json)
          if [ "$ids" = "null" ] || [ "$ids" = "[]" ]; then break; fi
          aws s3api delete-objects --bucket "$bucket" --delete "{\"Objects\":$ids,\"Quiet\":true}" >/dev/null
        done
      done
    fi
    aws s3api delete-bucket --bucket "$bucket"
    ;;
  *) echo "Action inconnue : $action" >&2; exit 2 ;;
esac
