variable "project" {
  type    = string
  default = "daniels-real-estate"
}
variable "environment" { type = string }
variable "aws_region" {
  type    = string
  default = "eu-west-1"
}
variable "image_tag" {
  type    = string
  default = "latest"
}
variable "az_count" {
  type    = number
  default = 2
}
variable "enable_nat_gateway" {
  type    = bool
  default = true
}
variable "single_nat_gateway" {
  type    = bool
  default = true
}
variable "frontend_cpu" {
  type    = number
  default = 256
}
variable "frontend_memory" {
  type    = number
  default = 512
}
variable "backend_cpu" {
  type    = number
  default = 512
}
variable "backend_memory" {
  type    = number
  default = 1024
}
variable "desired_count" {
  type    = number
  default = 1
}
variable "db_instance_class" {
  type    = string
  default = "db.t4g.micro"
}
variable "db_allocated_storage" {
  type    = number
  default = 20
}
variable "db_multi_az" {
  type    = bool
  default = false
}
variable "db_backup_retention_days" {
  type    = number
  default = 7
}
variable "db_deletion_protection" {
  type    = bool
  default = false
}
variable "domain_name" {
  type    = string
  default = ""
}
variable "hosted_zone_id" {
  type    = string
  default = ""
}
variable "alert_email" {
  type    = string
  default = ""
}
variable "enable_cloudfront" {
  type    = bool
  default = false
}
variable "log_retention_days" {
  type    = number
  default = 14
}
