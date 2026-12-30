variable "project" { type = string }
variable "environment" { type = string }
variable "frontend_bucket_name" { type = string }
variable "frontend_bucket_regional_domain" { type = string }
variable "certificate_arn" {
  type    = string
  default = ""
}
variable "domain_name" {
  type    = string
  default = ""
}
variable "tags" {
  type    = map(string)
  default = {}
}
