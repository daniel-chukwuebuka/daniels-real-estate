#!/usr/bin/env bash
# MANUAL infrastructure destruction — deletes AWS resources for an environment.
# Usage: ./scripts/terraform-destroy.sh dev
set -euo pipefail
ENV="${1:-dev}"
read -r -p "DESTROY all ${ENV} infrastructure? Type destroy: " CONFIRM
[ "$CONFIRM" = "destroy" ] || { echo "Cancelled."; exit 1; }
cd terraform
terraform destroy -var-file="environments/${ENV}/terraform.tfvars"
