locals {
  common_tags = {
    Project     = "Daniel’s Real Estate"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

module "networking" {
  source             = "./modules/networking"
  project            = var.project
  environment        = var.environment
  az_count           = var.az_count
  enable_nat_gateway = var.enable_nat_gateway
  single_nat_gateway = var.single_nat_gateway
  tags               = local.common_tags
}

module "security" {
  source      = "./modules/security"
  project     = var.project
  environment = var.environment
  vpc_id      = module.networking.vpc_id
  tags        = local.common_tags
}

module "ecr" {
  source      = "./modules/ecr"
  project     = var.project
  environment = var.environment
  tags        = local.common_tags
}

module "s3" {
  source      = "./modules/s3"
  project     = var.project
  environment = var.environment
  tags        = local.common_tags
}

module "database" {
  source                = "./modules/database"
  project               = var.project
  environment           = var.environment
  private_subnet_ids    = module.networking.private_subnet_ids
  database_sg_id        = module.security.database_sg_id
  instance_class        = var.db_instance_class
  allocated_storage     = var.db_allocated_storage
  multi_az              = var.db_multi_az
  backup_retention_days = var.db_backup_retention_days
  deletion_protection   = var.db_deletion_protection
  tags                  = local.common_tags
}

module "dns_ssl" {
  source         = "./modules/dns-ssl"
  project        = var.project
  environment    = var.environment
  domain_name    = var.domain_name
  hosted_zone_id = var.hosted_zone_id
  alb_dns_name   = module.load_balancer.alb_dns_name
  alb_zone_id    = module.load_balancer.alb_zone_id
  tags           = local.common_tags
}

module "load_balancer" {
  source            = "./modules/load-balancer"
  project           = var.project
  environment       = var.environment
  vpc_id            = module.networking.vpc_id
  public_subnet_ids = module.networking.public_subnet_ids
  alb_sg_id         = module.security.alb_sg_id
  certificate_arn   = module.dns_ssl.certificate_arn
  tags              = local.common_tags
}

# Application secret key in Secrets Manager (generated, never in code)
resource "random_password" "secret_key" {
  length  = 48
  special = false
}

resource "aws_secretsmanager_secret" "app" {
  name = "${var.project}-${var.environment}-app-secrets"
  tags = local.common_tags
}

resource "aws_secretsmanager_secret_version" "app" {
  secret_id = aws_secretsmanager_secret.app.id
  secret_string = jsonencode({
    SECRET_KEY   = random_password.secret_key.result
    DATABASE_URL = "postgresql+psycopg2://${module.database.username}:REPLACE_FROM_DB_SECRET@${module.database.address}:${module.database.port}/${module.database.db_name}"
  })
}

# Least-privilege: task role may read app secret + DB master secret, and use image/document buckets
data "aws_iam_policy_document" "task" {
  statement {
    actions = ["secretsmanager:GetSecretValue"]
    resources = [
      aws_secretsmanager_secret.app.arn,
      module.database.master_user_secret_arn,
    ]
  }
  statement {
    actions = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = [
      "${module.s3.bucket_arns["images"]}/*",
      "${module.s3.bucket_arns["documents"]}/*",
    ]
  }
  statement {
    actions   = ["s3:ListBucket"]
    resources = [module.s3.bucket_arns["images"], module.s3.bucket_arns["documents"]]
  }
}

resource "aws_iam_role_policy" "task" {
  name   = "${var.project}-${var.environment}-task-policy"
  role   = module.security.ecs_task_role_name
  policy = data.aws_iam_policy_document.task.json
}

data "aws_iam_policy_document" "execution_secrets" {
  statement {
    actions = ["secretsmanager:GetSecretValue"]
    resources = [
      aws_secretsmanager_secret.app.arn,
      module.database.master_user_secret_arn,
    ]
  }
}

resource "aws_iam_role_policy" "execution_secrets" {
  name   = "${var.project}-${var.environment}-execution-secrets"
  role   = module.security.ecs_execution_role_name
  policy = data.aws_iam_policy_document.execution_secrets.json
}

module "ecs" {
  source                    = "./modules/ecs"
  project                   = var.project
  environment               = var.environment
  private_subnet_ids        = module.networking.private_subnet_ids
  frontend_sg_id            = module.security.frontend_sg_id
  backend_sg_id             = module.security.backend_sg_id
  frontend_target_group_arn = module.load_balancer.frontend_target_group_arn
  backend_target_group_arn  = module.load_balancer.backend_target_group_arn
  execution_role_arn        = module.security.ecs_execution_role_arn
  task_role_arn             = module.security.ecs_task_role_arn
  frontend_image            = "${module.ecr.repository_urls["frontend"]}:${var.image_tag}"
  backend_image             = "${module.ecr.repository_urls["backend"]}:${var.image_tag}"
  frontend_cpu              = var.frontend_cpu
  frontend_memory           = var.frontend_memory
  backend_cpu               = var.backend_cpu
  backend_memory            = var.backend_memory
  desired_count             = var.desired_count
  aws_region                = var.aws_region
  log_retention_days        = var.log_retention_days
  backend_environment = {
    APP_NAME      = "Daniel’s Real Estate"
    CORS_ORIGINS  = var.domain_name == "" ? "http://${module.load_balancer.alb_dns_name}" : "https://${var.domain_name}"
    AWS_REGION    = var.aws_region
    AWS_S3_BUCKET = module.s3.bucket_names["documents"]
  }
  backend_secrets = {
    SECRET_KEY = "${aws_secretsmanager_secret.app.arn}:SECRET_KEY::"
  }
  tags = local.common_tags
}

module "monitoring" {
  source                = "./modules/monitoring"
  project               = var.project
  environment           = var.environment
  cluster_name          = module.ecs.cluster_name
  frontend_service_name = module.ecs.frontend_service_name
  backend_service_name  = module.ecs.backend_service_name
  alb_arn_suffix        = split("loadbalancer/", module.load_balancer.alb_arn)[1]
  alert_email           = var.alert_email
  tags                  = local.common_tags
}

module "cloudfront" {
  count                           = var.enable_cloudfront ? 1 : 0
  source                          = "./modules/cloudfront"
  project                         = var.project
  environment                     = var.environment
  frontend_bucket_name            = module.s3.bucket_names["frontend"]
  frontend_bucket_regional_domain = module.s3.frontend_bucket_regional_domain
  tags                            = local.common_tags
}
