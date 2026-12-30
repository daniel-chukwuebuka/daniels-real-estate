# DNS & SSL module — Daniel’s Real Estate

Optional Route 53 alias record to the ALB plus ACM certificate with DNS validation. Leave `domain_name`/`hosted_zone_id` empty to skip; the ALB then serves HTTP on its AWS DNS name. Note: ACM certificates for CloudFront must be in us-east-1.
