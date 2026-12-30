#!/usr/bin/env bash
# Terraform plan for an environment. Usage: ./scripts/terraform-plan.sh dev
set -euo pipefail
ENV="${1:-dev}"
cd terraform
terraform init
terraform plan -var-file="environments/${ENV}/terraform.tfvars"
