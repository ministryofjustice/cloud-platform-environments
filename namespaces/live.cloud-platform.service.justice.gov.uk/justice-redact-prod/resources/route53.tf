resource "aws_route53_zone" "justice_redact_prod" {
  name = var.domain

  tags = {
    business-unit          = var.business_unit
    application            = var.application
    is-production          = var.is_production
    environment-name       = var.environment
    owner                  = var.team_name
    infrastructure-support = var.infrastructure_support
    namespace              = var.namespace
  }
}

output "route53_zone_id" {
  description = "Route 53 Hosted Zone ID for justice-redact-prod"
  value       = aws_route53_zone.justice_redact_prod.zone_id
}

output "route53_name_servers" {
  description = "Name servers to delegate from the parent DNS zone"
  value       = aws_route53_zone.justice_redact_prod.name_servers
}