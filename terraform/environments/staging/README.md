# staging environment — Daniel’s Real Estate

Run from the `terraform/` folder:

```bash
cp environments/staging/terraform.tfvars.example environments/staging/terraform.tfvars
terraform init
terraform plan -var-file=environments/staging/terraform.tfvars
terraform apply -var-file=environments/staging/terraform.tfvars   # manual only, creates paid AWS resources
```

For remote state, copy `backend.tf.example` to `terraform/backend.tf` before `terraform init`.
