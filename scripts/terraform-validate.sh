#!/usr/bin/env bash
# Format check + validate Terraform (no AWS changes).
set -euo pipefail
cd terraform
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
echo "Terraform is valid."
