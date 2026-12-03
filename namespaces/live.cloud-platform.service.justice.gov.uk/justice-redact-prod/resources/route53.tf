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

resource "kubernetes_secret" "justice_redact_prod_zone" {
  metadata {
    name      = "justice-redact-prod-route53-output"
    namespace = var.namespace
  }

  data = {
    zone_id     = aws_route53_zone.justice_redact_prod.zone_id
    nameservers = join("\n", aws_route53_zone.justice_redact_prod.name_servers)
  }
}