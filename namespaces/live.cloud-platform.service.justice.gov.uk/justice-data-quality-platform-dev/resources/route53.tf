resource "aws_route53_zone" "justice-data-quality-platform-dev" {
  name = "dev.justice-data-quality-platform.service.justice.gov.uk"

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

resource "kubernetes_secret" "justice-data-quality-platform-dev_sec" {
  metadata {
    name      = "justice-data-quality-platform-dev-zone-output"
    namespace = var.namespace
  }

  data = {
    zone_id     = aws_route53_zone.justice-data-quality-platform-dev.zone_id
    nameservers = join("\n", aws_route53_zone.justice-data-quality-platform-dev.name_servers)
  }
}
