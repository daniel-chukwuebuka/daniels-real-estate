variable "project" { type = string }
variable "environment" { type = string }
variable "domain_name" {
  type    = string
  default = ""
}
variable "hosted_zone_id" {
  type    = string
  default = ""
}
variable "alb_dns_name" { type = string }
variable "alb_zone_id" { type = string }
variable "tags" {
  type    = map(string)
  default = {}
}
