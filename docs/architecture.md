# Architecture — Daniel’s Real Estate

```text
                         ┌────────────────────────────┐
   Users ── HTTPS ──────▶│ Application Load Balancer  │  (public subnets)
                         └──────┬──────────────┬──────┘
                       / (default)        /api/*, /health, /docs
                                ▼              ▼
                      ┌──────────────┐  ┌──────────────┐
                      │ ECS Fargate  │  │ ECS Fargate  │  (private subnets)
                      │  Frontend    │  │  Backend     │
                      │  React+nginx │  │  FastAPI     │
                      └──────────────┘  └──┬───┬───┬───┘
                                           │   │   │
                              ┌────────────▼┐ ┌▼─────────────┐ ┌▼──────────────┐
                              │ RDS Postgres│ │ S3 images +  │ │ Secrets Mgr   │
                              │  (private)  │ │  documents   │ │ DB + app keys │
                              └─────────────┘ └──────────────┘ └───────────────┘
   ECR: frontend/backend images · CloudWatch: logs + alarms · SNS: email alerts
   Optional: Route 53 + ACM custom domain · CloudFront + S3 static frontend
   CI/CD: GitHub Actions CI on push/PR · manual OIDC deploy workflow only
```

Security flow: ALB security group → frontend/backend task groups → database group.
Nothing except the ALB is reachable from the internet. NAT Gateway gives private
tasks outbound access (ECR pulls, AWS APIs) — the main fixed cost in dev.
