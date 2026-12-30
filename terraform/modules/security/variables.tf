variable "project" { type = string }
variable "environment" { type = string }
variable "vpc_id" { type = string }
variable "frontend_port" {
  type    = number
  default = 80
}
variable "backend_port" {
  type    = number
  default = 8000
}
variable "db_port" {
  type    = number
  default = 5432
}
variable "tags" {
  type    = map(string)
  default = {}
}
