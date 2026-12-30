# Daniel’s Real Estate

A full-stack real estate property management platform built with React, FastAPI, PostgreSQL, Docker, Terraform, AWS and GitHub Actions.

> **Nothing in this repository deploys automatically.** CI runs tests and builds.
> Deployment is a manual GitHub Actions workflow or manual Terraform commands,
> executed by you in your own AWS account.

## 1. Project architecture

See [docs/architecture.md](docs/architecture.md). Users reach an Application Load
Balancer; `/` goes to the React frontend on ECS Fargate, `/api/*` to the FastAPI
backend on ECS Fargate. The backend uses private RDS PostgreSQL, private S3
buckets for images/documents, and AWS Secrets Manager. Images live in ECR;
logs and alarms go to CloudWatch/SNS. Optional Route 53 + ACM custom domain
and CloudFront static delivery are included.

## 2. Technology stack

React + Vite + Tailwind CSS · FastAPI + SQLAlchemy + Alembic + Pydantic ·
PostgreSQL · Docker · Terraform · AWS (VPC, ECS Fargate, ALB, RDS, ECR, S3,
CloudFront, CloudWatch, Route 53, ACM, Secrets Manager, IAM) · GitHub Actions.

## 3. Repository structure

```text
daniels-real-estate/
├── frontend/            React app + Dockerfile + nginx.conf
├── backend/             FastAPI app + Dockerfile + Alembic + tests
├── terraform/
│   ├── modules/         networking, security, ecr, ecs, load-balancer,
│   │                    database, s3, cloudfront, monitoring, dns-ssl
│   ├── environments/    dev / staging / prod tfvars + backend examples
│   ├── main.tf variables.tf outputs.tf versions.tf provider.tf
│   └── terraform.tfvars.example
├── .github/workflows/   ci.yml (automatic) · deploy.yml (manual only)
├── scripts/             build, test, ECR, Terraform, migration scripts
├── docs/architecture.md
├── docker-compose.yml   local frontend + backend + PostgreSQL
└── .env.example
```

## 4. Docker setup (local)

```bash
cp .env.example .env          # local placeholders
docker compose up --build     # frontend :8080, backend :8000, postgres :5432
docker compose exec backend alembic upgrade head   # database migrations
```

Open http://localhost:8080 (app) and http://localhost:8000/docs (Swagger UI).
Images are tagged `daniels-real-estate-frontend:<tag>` and
`daniels-real-estate-backend:<tag>`; use the Git SHA as the tag in AWS.

## 5–7. Terraform structure, modules, AWS services

Root module in `terraform/` composes reusable modules: **networking** (VPC,
public/private subnets, IGW, NAT, route tables), **security** (least-privilege
security groups, ECS IAM roles), **ecr** (scan-on-push, lifecycle), **ecs**
(Fargate services, health checks, logs, rollback circuit breaker),
**load-balancer** (ALB, target groups, HTTP→HTTPS), **database** (private RDS
PostgreSQL, backups, Secrets Manager master password), **s3** (private
versioned encrypted buckets), **cloudfront** (optional OAC delivery),
**monitoring** (SNS + CPU/memory/5xx alarms), **dns-ssl** (optional Route 53 +
ACM). Each module has its own README.

## 8. AWS account preparation

1. Create/use your AWS account; enable MFA on the root user; do not use root daily.
2. Create an IAM user or role for Terraform with least-privilege permissions.
3. Install AWS CLI + Terraform locally; run `aws configure` (your own keys).
4. **Set a budget first:** AWS Budgets → create a monthly cost budget with
   email alerts at 50/80/100%. See cost section below.
5. Optional remote state: create an S3 bucket (versioning on) and a DynamoDB
   table with partition key `LockID` for state locking, then copy an
   environment `backend.tf.example` to `terraform/backend.tf`.

## 9–11. GitHub configuration and IAM OIDC

Repository secrets: `AWS_DEPLOY_ROLE_ARN`. Repository variables: `AWS_REGION`,
`ECR_FRONTEND_REPOSITORY`, `ECR_BACKEND_REPOSITORY`, `ECS_CLUSTER`,
`FRONTEND_SERVICE`, `BACKEND_SERVICE` (values come from Terraform outputs).

OIDC setup (one time, in your AWS account):
1. IAM → Identity providers → Add provider → OpenID Connect,
   URL `https://token.actions.githubusercontent.com`, audience `sts.amazonaws.com`.
2. Create an IAM role trusted by that provider, restricted to your repo, e.g.
   condition `token.actions.githubusercontent.com:sub` =
   `repo:YOUR-USERNAME/daniels-real-estate:environment:prod`.
3. Attach least-privilege policies: ECR push to the two repositories, ECS
   update/describe for the cluster/services, `iam:PassRole` for the ECS roles.
4. Put the role ARN in the `AWS_DEPLOY_ROLE_ARN` secret. No AWS keys in GitHub.
5. Settings → Environments → create `dev`, `staging`, `prod`; add required
   reviewers to `prod` so deployment needs approval.

## 12–16. ECR, Terraform init/validate/plan/apply (manual)

```bash
cd terraform
cp environments/dev/terraform.tfvars.example environments/dev/terraform.tfvars
terraform fmt -recursive          # format code
terraform init                    # download providers, configure backend
terraform validate                # syntax/reference check
terraform plan -var-file=environments/dev/terraform.tfvars    # preview, no changes
terraform apply -var-file=environments/dev/terraform.tfvars   # MANUAL: creates paid resources
terraform output                  # ALB URL, ECR URLs, cluster, secret ARNs
```

## 17–19. Build, push and deploy images (manual)

```bash
./scripts/ecr-login.sh
ECR_FRONTEND=<frontend-repo-url> ECR_BACKEND=<backend-repo-url> ./scripts/push-images.sh
# then either re-apply Terraform with image_tag=<git-sha>,
# or run the manual "Deploy" GitHub Actions workflow and pick the environment.
```

First deployment order: Terraform apply (creates ECR/ECS/RDS) → push images →
set the real `DATABASE_URL` in the app secret (RDS master password is in the
`database_secret_arn` output; compose the URL and update the app secret in
Secrets Manager) → run migrations → force a new ECS deployment if needed.

## 20. Database migration, backup and recovery

```bash
# one-off ECS task with the backend image, command override:
aws ecs run-task --cluster <cluster> --launch-type FARGATE \
  --task-definition daniels-real-estate-<env>-backend \
  --overrides '{"containerOverrides":[{"name":"backend","command":["alembic","upgrade","head"]}]}' \
  --network-configuration 'awsvpcConfiguration={subnets=[<private-subnet>],securityGroups=[<backend-sg>]}'
```

Backups: RDS automated backups (retention per environment) plus manual
snapshots before major changes. Recovery: restore a snapshot to a new
instance, update the app secret `DATABASE_URL`, redeploy the backend service.

## 21. Testing

```bash
./scripts/test.sh        # frontend build + backend pytest
./scripts/terraform-validate.sh
```

## 22. Monitoring and logging

CloudWatch log groups `/ecs/daniels-real-estate-<env>-frontend|backend`;
alarms for backend/frontend CPU, backend memory and ALB 5xx notify the SNS
topic (set `alert_email`). ECS Container Insights is enabled.

## 23. Troubleshooting

- **Tasks won't start:** check ECS service events and CloudWatch logs; usually
  image not pushed yet, wrong `image_tag`, or secret access denied.
- **Backend unhealthy:** target group health check is `/health`; verify
  `DATABASE_URL` secret and database security group.
- **Frontend loads, API fails:** ALB rule sends `/api/*` to backend; check
  backend target health and `CORS_ORIGINS`.
- **Terraform state lock:** another run holds the DynamoDB lock; wait, or
  `terraform force-unlock <id>` only if you are sure no run is active.

## 24. Rollback

ECS deployment circuit breaker rolls back failed deployments automatically.
Manual rollback: redeploy the previous image tag (Terraform `image_tag` or
`aws ecs update-service --task-definition <previous-revision>`).

## 25. Destroy infrastructure

```bash
./scripts/terraform-destroy.sh dev    # manual, asks for confirmation
```

Prod has deletion protection and a final snapshot; disable protection first
if you truly intend to delete production.

## AWS cost awareness

Resources that incur ongoing charges: **NAT Gateway** (hourly + data, often
the biggest dev cost — single NAT is the default; disable it only if tasks
don't need outbound access), **RDS** instance + storage + backups, **ECS
Fargate** vCPU/memory per running task, **ALB** hourly + LCUs, **CloudWatch**
logs/alarms/Container Insights, **S3** storage/requests, **CloudFront**
requests/data transfer, ECR storage, Secrets Manager per secret, Route 53
hosted zone. Create an AWS Budget with alerts before applying, use dev sizing
for learning, and destroy environments you are not using.

## Push this repository to GitHub yourself

```bash
git init
git add .
git commit -m "Daniel’s Real Estate: full-stack app with Docker, Terraform and CI/CD"
git branch -M main
git remote add origin https://github.com/YOUR-USERNAME/daniels-real-estate.git
git push -u origin main
```

Create the empty `daniels-real-estate` repository on GitHub first (no README),
then run the commands above.
