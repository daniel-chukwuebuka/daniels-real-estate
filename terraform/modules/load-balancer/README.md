# Load balancer module — Daniel’s Real Estate

ALB with frontend target group (default) and backend target group for `/api/*`, `/health`, `/docs`. HTTP forwards when no certificate is supplied; with an ACM certificate it redirects HTTP→HTTPS.
