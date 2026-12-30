# CloudFront module — Daniel’s Real Estate

Optional static-frontend delivery from the private S3 frontend bucket via Origin Access Control, HTTPS redirect, SPA fallback and optional ACM custom domain. Note: the primary deployment serves the frontend from ECS behind the ALB; use CloudFront if you publish the built assets to S3 instead.
