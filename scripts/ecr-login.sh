#!/usr/bin/env bash
# Login Docker to Amazon ECR. Requires AWS CLI configured. Usage: AWS_REGION=eu-west-1 ./scripts/ecr-login.sh
set -euo pipefail
REGION="${AWS_REGION:-eu-west-1}"
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com"
echo "Logged in to ECR for account ${ACCOUNT_ID} (${REGION})."
