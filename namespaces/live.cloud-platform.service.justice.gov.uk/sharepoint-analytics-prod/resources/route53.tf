resource "aws_route53_zone" "sharepoint-analytics-prod" {
  name = "sharepoint-analytics.service.justice.gov.uk"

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

resource "kubernetes_secret" "sharepoint-analytics-prod_sec" {
  metadata {
    name      = "sharepoint-analytics-prod-zone-output"
    namespace = var.namespace
  }

  data = {
    zone_id     = aws_route53_zone.sharepoint-analytics-prod.zone_id
    nameservers = join("\n", aws_route53_zone.sharepoint-analytics-prod.name_servers)
  }
}

# Sub-delegate dev inside the prod zone. This zone is authoritative for everything beneath
# sharepoint-analytics.service.justice.gov.uk, so without this record resolvers get NXDOMAIN for
# dev.sharepoint-analytics.service.justice.gov.uk and the dev certificate never issues.
# Nameservers are hardcoded so prod does not depend on the dev zone.
resource "aws_route53_record" "dev_ns_delegation" {
  zone_id = aws_route53_zone.sharepoint-analytics-prod.zone_id
  name    = "dev.sharepoint-analytics.service.justice.gov.uk"
  type    = "NS"
  ttl     = 300
  records = [
    "ns-1001.awsdns-61.net",
    "ns-1379.awsdns-44.org",
    "ns-1590.awsdns-06.co.uk",
    "ns-273.awsdns-34.com",
  ]
}
