#!/usr/bin/env bash
set -euo pipefail

AWS_REGION="us-east-1"
AWS_PARAMETER="/roboshop/dev/rds_endpoint"
MANIFEST="kubernetes/shipping/manifest.yaml"

for command in aws kubectl envsubst; do
  command -v "$command" >/dev/null 2>&1 || {
    echo "ERROR: Required command not found: $command" >&2
    exit 1
  }
done

[[ -f "$MANIFEST" ]] || {
  echo "ERROR: Shipping manifest not found: $MANIFEST" >&2
  exit 1
}

RDS_ENDPOINT="$(aws ssm get-parameter \
  --region "$AWS_REGION" \
  --name "$AWS_PARAMETER" \
  --query 'Parameter.Value' \
  --output text)"

[[ -n "$RDS_ENDPOINT" && "$RDS_ENDPOINT" != "None" ]] || {
  echo "ERROR: RDS endpoint was not returned by SSM." >&2
  exit 1
}

export RDS_ENDPOINT
envsubst '${RDS_ENDPOINT}' < "$MANIFEST" | kubectl apply -f -
