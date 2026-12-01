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

# Sub-delegate dev inside the prod zone as well as in the parent service.justice.gov.uk zone.
# Resolvers that use QNAME minimisation reach dev through this zone, so without this record
# they get NXDOMAIN for dev.justice-data-quality-platform.service.justice.gov.uk.
resource "aws_route53_record" "dev_ns_delegation" {
  zone_id = aws_route53_zone.justice-data-quality-platform-prod.zone_id
  name    = "dev.justice-data-quality-platform.service.justice.gov.uk"
  type    = "NS"
  ttl     = 300
  records = [
    "ns-1294.awsdns-33.org",
    "ns-1537.awsdns-00.co.uk",
    "ns-440.awsdns-55.com",
    "ns-866.awsdns-44.net",
  ]
}
