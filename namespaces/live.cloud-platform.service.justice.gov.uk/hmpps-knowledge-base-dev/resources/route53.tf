# DRAFT: hosted zone for the CDN domain. The parent zone (hmpps.service.justice.gov.uk) owner must add
# an NS record delegating the domain to the name servers in the secret below, otherwise certificate
# validation will not complete.
resource "aws_route53_zone" "documents" {
  name = local.documents_domain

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

resource "kubernetes_secret" "documents_route53_zone" {
  metadata {
    name      = "hmpps-knowledge-base-documents-route53-zone-output"
    namespace = var.namespace
  }

  data = {
    zone_id      = aws_route53_zone.documents.zone_id
    name_servers = join("\n", aws_route53_zone.documents.name_servers)
  }
}

resource "aws_route53_record" "documents_cert_validation" {
  for_each = {
    for o in aws_acm_certificate.documents.domain_validation_options : o.domain_name => {
      name   = o.resource_record_name
      type   = o.resource_record_type
      record = o.resource_record_value
    }
  }

  zone_id         = aws_route53_zone.documents.zone_id
  name            = each.value.name
  type            = each.value.type
  records         = [each.value.record]
  ttl             = 60
  allow_overwrite = true
}

resource "aws_route53_record" "documents" {
  zone_id = aws_route53_zone.documents.zone_id
  name    = local.documents_domain
  type    = "A"

  alias {
    name                   = module.documents_cloudfront.cloudfront_url
    zone_id                = module.documents_cloudfront.cloudfront_hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "documents_ipv6" {
  zone_id = aws_route53_zone.documents.zone_id
  name    = local.documents_domain
  type    = "AAAA"

  alias {
    name                   = module.documents_cloudfront.cloudfront_url
    zone_id                = module.documents_cloudfront.cloudfront_hosted_zone_id
    evaluate_target_health = false
  }
}
