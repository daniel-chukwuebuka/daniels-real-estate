variable "project" { type = string }
variable "environment" { type = string }
variable "private_subnet_ids" { type = list(string) }
variable "frontend_sg_id" { type = string }
variable "backend_sg_id" { type = string }
variable "frontend_target_group_arn" { type = string }
variable "backend_target_group_arn" { type = string }
variable "execution_role_arn" { type = string }
variable "task_role_arn" { type = string }
variable "frontend_image" { type = string }
variable "backend_image" { type = string }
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
variable "aws_region" { type = string }
variable "backend_environment" {
  type    = map(string)
  default = {}
}
variable "backend_secrets" {
  type    = map(string)
  default = {}
}
variable "log_retention_days" {
  type    = number
  default = 14
}
variable "tags" {
  type    = map(string)
  default = {}
}
