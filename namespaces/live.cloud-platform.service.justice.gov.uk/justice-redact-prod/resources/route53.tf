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

resource "aws_route53_record" "spf_null" {
  zone_id = aws_route53_zone.justice_redact_prod.zone_id
  name    = ""
  type    = "TXT"
  ttl     = 3600
  records = ["v=spf1 -all"]
}

resource "aws_route53_record" "dmarc_reject" {
  zone_id = aws_route53_zone.justice_redact_prod.zone_id
  name    = "_dmarc"
  type    = "TXT"
  ttl     = 3600
  records = ["v=DMARC1;p=reject;rua=mailto:dmarc-rua@dmarc.service.gov.uk;"]
}

resource "aws_route53_record" "mx_null" {
  zone_id = aws_route53_zone.justice_redact_prod.zone_id
  name    = ""
  type    = "MX"
  ttl     = 3600
  records = ["0 ."]
}

resource "aws_route53_record" "dkim_wildcard_null" {
  zone_id = aws_route53_zone.justice_redact_prod.zone_id
  name    = "*._domainkey"
  type    = "TXT"
  ttl     = 3600
  records = ["v=DKIM1; p="]
}