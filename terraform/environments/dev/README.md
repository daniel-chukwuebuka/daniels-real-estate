# dev environment — Daniel’s Real Estate

Run from the `terraform/` folder:

```bash
cp environments/dev/terraform.tfvars.example environments/dev/terraform.tfvars
terraform init
terraform plan -var-file=environments/dev/terraform.tfvars
terraform apply -var-file=environments/dev/terraform.tfvars   # manual only, creates paid AWS resources
```

For remote state, copy `backend.tf.example` to `terraform/backend.tf` before `terraform init`.
