resource "aws_route53_zone" "asset-lifecycle-hub-dev" {
  name = "dev.asset-lifecycle-hub.service.justice.gov.uk"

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

resource "kubernetes_secret" "asset-lifecycle-hub-dev_sec" {
  metadata {
    name      = "asset-lifecycle-hub-dev-zone-output"
    namespace = var.namespace
  }

  data = {
    zone_id     = aws_route53_zone.asset-lifecycle-hub-dev.zone_id
    nameservers = join("\n", aws_route53_zone.asset-lifecycle-hub-dev.name_servers)
  }
}
