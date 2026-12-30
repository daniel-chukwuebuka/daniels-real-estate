variable "project" { type = string }
variable "environment" { type = string }
variable "private_subnet_ids" { type = list(string) }
variable "database_sg_id" { type = string }
variable "instance_class" {
  type    = string
  default = "db.t4g.micro"
}
variable "allocated_storage" {
  type    = number
  default = 20
}
variable "db_name" {
  type    = string
  default = "daniels_real_estate"
}
variable "db_username" {
  type    = string
  default = "dre_admin"
}
variable "backup_retention_days" {
  type    = number
  default = 7
}
variable "multi_az" {
  type    = bool
  default = false
}
variable "deletion_protection" {
  type    = bool
  default = false
}
variable "tags" {
  type    = map(string)
  default = {}
}
