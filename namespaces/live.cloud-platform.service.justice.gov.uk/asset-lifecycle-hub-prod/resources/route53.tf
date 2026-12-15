resource "aws_route53_zone" "asset-lifecycle-hub-prod" {
  name = "asset-lifecycle-hub.service.justice.gov.uk"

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

resource "kubernetes_secret" "asset-lifecycle-hub-prod_sec" {
  metadata {
    name      = "asset-lifecycle-hub-prod-zone-output"
    namespace = var.namespace
  }

  data = {
    zone_id     = aws_route53_zone.asset-lifecycle-hub-prod.zone_id
    nameservers = join("\n", aws_route53_zone.asset-lifecycle-hub-prod.name_servers)
  }
}

# Sub-delegate dev inside the prod zone. This zone is authoritative for everything beneath
# asset-lifecycle-hub.service.justice.gov.uk, so without this record resolvers get NXDOMAIN for
# dev.asset-lifecycle-hub.service.justice.gov.uk and the dev certificate never issues.
# Nameservers are hardcoded so prod does not depend on the dev zone.
resource "aws_route53_record" "dev_ns_delegation" {
  zone_id = aws_route53_zone.asset-lifecycle-hub-prod.zone_id
  name    = "dev.asset-lifecycle-hub.service.justice.gov.uk"
  type    = "NS"
  ttl     = 300
  records = [
    "ns-1014.awsdns-62.net",
    "ns-1300.awsdns-34.org",
    "ns-1986.awsdns-56.co.uk",
    "ns-225.awsdns-28.com",
  ]
}
