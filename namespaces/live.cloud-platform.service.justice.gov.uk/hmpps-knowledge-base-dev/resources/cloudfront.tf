locals {
  documents_domain = "cdn.knowledge-base-dev.hmpps.service.justice.gov.uk"
}

# Signing key pair. NOTE: the private key is stored in Terraform state.
resource "tls_private_key" "documents_signing" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "aws_acm_certificate" "documents" {
  provider          = aws.us_east_1
  domain_name       = local.documents_domain
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

# Blocks until the DNS validation CNAME (see output below) exists in the zone for the domain
resource "aws_acm_certificate_validation" "documents" {
  provider        = aws.us_east_1
  certificate_arn = aws_acm_certificate.documents.arn
}

output "documents_acm_validation_records" {
  description = "DNS records to create to validate the certificate"
  value = [
    for o in aws_acm_certificate.documents.domain_validation_options : {
      name  = o.resource_record_name
      type  = o.resource_record_type
      value = o.resource_record_value
    }
  ]
}

module "documents_cloudfront" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-cloudfront?ref=1.2.0"

  bucket_id          = module.hmpps_knowledge_base_s3_data_store.bucket_name
  bucket_domain_name = module.hmpps_knowledge_base_s3_data_store.bucket_domain_name

  aliases          = [local.documents_domain]
  aliases_cert_arn = aws_acm_certificate_validation.documents.certificate_arn

  # is there a free option?
  price_class = "PriceClass_100"

  # Requires valid signatures from this key; unsigned requests are rejected
  trusted_public_keys = [{
    encoded_key = tls_private_key.documents_signing.public_key_pem
    comment     = "hmpps-knowledge-base-dev documents signing key"
    associate   = true
  }]

  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  namespace              = var.namespace
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
}

resource "kubernetes_secret" "documents_cloudfront_signing" {
  metadata {
    name      = "hmpps-knowledge-base-documents-cloudfront"
    namespace = var.namespace
  }

  data = {
    domain      = local.documents_domain
    key_pair_id = jsondecode(module.documents_cloudfront.cloudfront_public_keys)[0].id
    private_key = tls_private_key.documents_signing.private_key_pem
  }
}

# Point the custom domain at the distribution (needs the DNS zone owner)
output "documents_cloudfront_domain_name" {
  description = "Create a CNAME from the custom domain to this value"
  value       = module.documents_cloudfront.cloudfront_url
}
