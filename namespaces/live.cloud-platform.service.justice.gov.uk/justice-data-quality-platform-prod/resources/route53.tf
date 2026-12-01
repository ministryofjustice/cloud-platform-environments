resource "aws_route53_zone" "justice-data-quality-platform-prod" {
  name = "justice-data-quality-platform.service.justice.gov.uk"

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

resource "kubernetes_secret" "justice-data-quality-platform-prod_sec" {
  metadata {
    name      = "justice-data-quality-platform-prod-zone-output"
    namespace = var.namespace
  }

  data = {
    zone_id     = aws_route53_zone.justice-data-quality-platform-prod.zone_id
    nameservers = join("\n", aws_route53_zone.justice-data-quality-platform-prod.name_servers)
  }
}

# Create the dev hosted zone before applying this delegation.
data "aws_route53_zone" "dev" {
  name         = "dev.justice-data-quality-platform.service.justice.gov.uk."
  private_zone = false
}

resource "aws_route53_record" "dev_ns_delegation" {
  zone_id = aws_route53_zone.justice-data-quality-platform-prod.zone_id
  name    = data.aws_route53_zone.dev.name
  type    = "NS"
  ttl     = 300
  records = data.aws_route53_zone.dev.name_servers
}
