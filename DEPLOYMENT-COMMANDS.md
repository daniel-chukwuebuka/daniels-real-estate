# Deployment Commands — Daniel’s Real Estate

Every command needed to deploy Daniel’s Real Estate to AWS manually, in order.
Run phase by phase. Nothing here runs automatically.

## Phase 0 — Install tools (once)

```bash
aws --version          # AWS CLI v2
terraform --version    # Terraform >= 1.6
docker --version
git --version
aws configure          # enter YOUR access key, secret, region eu-west-1, output json
aws sts get-caller-identity   # confirm you are in your account
```

## Phase 1 — Get the code + push workflows

```bash
git clone https://github.com/daniel-chukwuebuka/daniels-real-estate.git
cd daniels-real-estate
# copy the .github folder into this project, then:
git add .github
git commit -m "Add GitHub Actions CI and manual deploy workflows"
git push
```

## Phase 2 — Test locally first

```bash
cp .env.example .env
docker compose up --build -d
docker compose exec backend alembic upgrade head
docker compose ps
curl http://localhost:8000/health
# open http://localhost:8080 — register, login, add a property
docker compose down
```

## Phase 3 — Terraform state backend (once, recommended)

```bash
aws s3api create-bucket --bucket daniels-real-estate-terraform-state \
  --region eu-west-1 --create-bucket-configuration LocationConstraint=eu-west-1
aws s3api put-bucket-versioning --bucket daniels-real-estate-terraform-state \
  --versioning-configuration Status=Enabled
aws dynamodb create-table --table-name daniels-real-estate-terraform-locks \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST --region eu-west-1
cp terraform/environments/dev/backend.tf.example terraform/backend.tf
```

## Phase 4 — Provision infrastructure (creates PAID AWS resources)

Set an AWS Budget alert first (Billing → Budgets). NAT Gateway, ALB and RDS
charge hourly even when idle.

```bash
cd terraform
cp environments/dev/terraform.tfvars.example environments/dev/terraform.tfvars
terraform fmt -recursive
terraform init
terraform validate
terraform plan -var-file=environments/dev/terraform.tfvars
terraform apply -var-file=environments/dev/terraform.tfvars   # type yes
terraform output        # save: alb_dns_name, ecr_repository_urls, secret ARNs
cd ..
```

## Phase 5 — Build and push images to ECR

```bash
export AWS_REGION=eu-west-1
./scripts/ecr-login.sh
ECR_FRONTEND=<frontend-url-from-terraform-output> \
ECR_BACKEND=<backend-url-from-terraform-output> \
./scripts/push-images.sh
git rev-parse --short HEAD    # note this tag, e.g. a1b2c3d
```

## Phase 6 — Set the real DATABASE_URL secret

```bash
# 1. Get the DB password from the RDS-managed secret:
aws secretsmanager get-secret-value --secret-id <database_secret_arn> \
  --query SecretString --output text
# 2. Update the app secret with the real URL (password from step 1):
aws secretsmanager put-secret-value --secret-id <app_secret_arn> \
  --secret-string '{"SECRET_KEY":"<keep-existing>","DATABASE_URL":"postgresql+psycopg2://dre_admin:<DB_PASSWORD>@<db-address>:5432/daniels_real_estate"}'
```

## Phase 7 — Point ECS at your images + run migrations

```bash
cd terraform
terraform apply -var-file=environments/dev/terraform.tfvars -var="image_tag=<git-sha>"
cd ..
aws ecs run-task --cluster daniels-real-estate-dev-cluster \
  --launch-type FARGATE \
  --task-definition daniels-real-estate-dev-backend \
  --overrides '{"containerOverrides":[{"name":"backend","command":["alembic","upgrade","head"]}]}' \
  --network-configuration 'awsvpcConfiguration={subnets=[<private-subnet-id>],securityGroups=[<backend-sg-id>],assignPublicIp=DISABLED}'
```

## Phase 8 — Verify deployment

```bash
aws ecs describe-services --cluster daniels-real-estate-dev-cluster \
  --services daniels-real-estate-dev-frontend daniels-real-estate-dev-backend \
  --query 'services[].{name:serviceName,running:runningCount,desired:desiredCount}'
curl http://<alb_dns_name>/health
# open http://<alb_dns_name> — register, login, test everything
aws logs tail /ecs/daniels-real-estate-dev-backend --follow
```

## Phase 9 — Future updates (each release)

```bash
git add . && git commit -m "your change" && git push
./scripts/push-images.sh
cd terraform && terraform apply -var-file=environments/dev/terraform.tfvars -var="image_tag=<new-sha>"
# OR GitHub Actions → Deploy workflow → Run workflow → choose environment
```

## Phase 10 — Rollback / destroy

```bash
# rollback: re-apply with the previous image tag
cd terraform
terraform apply -var-file=environments/dev/terraform.tfvars -var="image_tag=<old-sha>"
cd ..
# destroy everything when done testing (stops charges):
./scripts/terraform-destroy.sh dev
```
