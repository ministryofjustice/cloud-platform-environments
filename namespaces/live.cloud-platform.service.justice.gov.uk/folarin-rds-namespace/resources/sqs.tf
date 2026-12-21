module "sqs" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-sqs?ref=5.1.3"

  # Queue configuration
  sqs_name        = "ip-tracing-test"
  encrypt_sqs_kms = "true"

  # Tags
  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name # also used for naming the queue
  namespace              = var.namespace
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
}

resource "kubernetes_secret" "sqs" {
  metadata {
    name      = "sqs-output"
    namespace = var.namespace
  }

  data = {
    sqs_id   = module.sqs.sqs_id
    sqs_arn  = module.sqs.sqs_arn
    sqs_name = module.sqs.sqs_name
  }
}
