output "certificate_arn" { value = local.enabled ? aws_acm_certificate_validation.this[0].certificate_arn : "" }
output "app_fqdn" { value = local.enabled ? aws_route53_record.app[0].fqdn : "" }
