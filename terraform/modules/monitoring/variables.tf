variable "project" { type = string }
variable "environment" { type = string }
variable "cluster_name" { type = string }
variable "frontend_service_name" { type = string }
variable "backend_service_name" { type = string }
variable "alb_arn_suffix" { type = string }
variable "alert_email" {
  type    = string
  default = ""
}
variable "tags" {
  type    = map(string)
  default = {}
}
