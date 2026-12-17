# Deploys Envoy HTTPS forward proxy and creates proxy environment secret.
# For guidance see: https://tech-docs.hmpps.service.justice.gov.uk/how-to-guides/retrofitting-egress-controls-with-envoy-proxy

module "hmpps_egress_controls" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-hmpps-egress-controls?ref=0.0.11"

  enable_envoy_setup     = true
  enable_egress_controls = true 

  namespace = var.namespace
  vpc_name  = var.vpc_name

  envoy_extra_allowed_hosts_exact = [
    "www.gov.uk", # required for fetching bank-holidays.json file
    "o345774.ingest.sentry.io",
    "moj-reg-dev.s3.eu-west-2.amazonaws.com", # the purposeful activity report job exports here
    "sts.amazonaws.com", # AWS STS for IAM authentication
    "rds.amazonaws.com", # AWS RDS
    "sqs.eu-west-2.amazonaws.com" # AWS SQS
  ]

  envoy_extra_allowed_hosts_suffixes = [
    ".amazonaws.com" # Allow all AWS service endpoints
  ]

}