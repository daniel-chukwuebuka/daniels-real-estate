# prod environment — Daniel’s Real Estate

Run from the `terraform/` folder:

```bash
cp environments/prod/terraform.tfvars.example environments/prod/terraform.tfvars
terraform init
terraform plan -var-file=environments/prod/terraform.tfvars
terraform apply -var-file=environments/prod/terraform.tfvars   # manual only, creates paid AWS resources
```

For remote state, copy `backend.tf.example` to `terraform/backend.tf` before `terraform init`.
