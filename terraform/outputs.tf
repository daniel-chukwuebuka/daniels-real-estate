output "alb_dns_name" { value = module.load_balancer.alb_dns_name }
output "application_url" {
  value = var.domain_name == "" ? "http://${module.load_balancer.alb_dns_name}" : "https://${var.domain_name}"
}
output "ecr_repository_urls" { value = module.ecr.repository_urls }
output "ecs_cluster_name" { value = module.ecs.cluster_name }
output "frontend_service_name" { value = module.ecs.frontend_service_name }
output "backend_service_name" { value = module.ecs.backend_service_name }
output "database_endpoint" { value = module.database.endpoint }
output "database_secret_arn" { value = module.database.master_user_secret_arn }
output "app_secret_arn" { value = aws_secretsmanager_secret.app.arn }
output "s3_buckets" { value = module.s3.bucket_names }
output "cloudfront_domain" { value = var.enable_cloudfront ? module.cloudfront[0].domain_name : "" }
