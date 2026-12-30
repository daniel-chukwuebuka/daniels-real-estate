#!/usr/bin/env bash
# MANUAL infrastructure provisioning — creates PAID AWS resources.
# Usage: ./scripts/terraform-apply.sh dev
set -euo pipefail
ENV="${1:-dev}"
read -r -p "Apply Terraform for ${ENV}? This creates paid AWS resources. Type yes: " CONFIRM
[ "$CONFIRM" = "yes" ] || { echo "Cancelled."; exit 1; }
cd terraform
terraform init
terraform apply -var-file="environments/${ENV}/terraform.tfvars"
