#!/usr/bin/env bash
# Crée le bucket d'état (chiffré, versionné, privé, TLS obligatoire) avec AWS CLI.
# Learner Lab : Terraform ne peut pas créer de bucket (appel GetBucketObjectLockConfiguration refusé).
# Usage : bootstrap-lab/create-state-bucket.sh [region] [project]
set -euo pipefail
REGION="${1:-us-east-1}"; PROJECT="${2:-cloud5}"
export AWS_DEFAULT_REGION="$REGION"
ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
B="tfstate-${PROJECT}-${ACCOUNT}"

if ! aws s3api head-bucket --bucket "$B" 2>/dev/null; then
  if [ "$REGION" = "us-east-1" ]; then aws s3api create-bucket --bucket "$B"
  else aws s3api create-bucket --bucket "$B" --create-bucket-configuration "LocationConstraint=$REGION"; fi
fi
aws s3api put-bucket-versioning --bucket "$B" --versioning-configuration Status=Enabled
aws s3api put-bucket-encryption --bucket "$B" --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
aws s3api put-public-access-block --bucket "$B" --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
aws s3api put-bucket-policy --bucket "$B" --policy "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Sid\":\"DenyInsecureTransport\",\"Effect\":\"Deny\",\"Principal\":\"*\",\"Action\":\"s3:*\",\"Resource\":[\"arn:aws:s3:::$B\",\"arn:aws:s3:::$B/*\"],\"Condition\":{\"Bool\":{\"aws:SecureTransport\":\"false\"}}}]}"
echo "Bucket d'état prêt : $B"
