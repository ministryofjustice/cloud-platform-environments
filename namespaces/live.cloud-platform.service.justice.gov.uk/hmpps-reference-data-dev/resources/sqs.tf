# Create SQS queue
module "hmpps_reference_data_sqs" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-sqs?ref=5.1.3"

  sqs_name        = "hmpps-reference-data-sqs"
  encrypt_sqs_kms = true

  redrive_policy = jsonencode({
    deadLetterTargetArn = module.hmpps_reference_data_dlq.sqs_arn
    maxReceiveCount     = 5
  })

  # Tags
  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  namespace              = var.namespace
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
}

# Define queue access policy
data "aws_iam_policy_document" "sqs_queue_policy" {
  statement {
    effect    = "Allow"
    actions   = ["sqs:SendMessage"]
    resources = [module.hmpps_reference_data_sqs.sqs_arn]

    principals {
      type        = "AWS"
      identifiers = ["*"]
    }

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [module.hmpps_reference_data_dev_sns.topic_arn]
    }
  }
}

# Attach policy to SQS queue
resource "aws_sqs_queue_policy" "sqs_queue_policy" {
  queue_url = module.hmpps_reference_data_sqs.sqs_id
  policy    = data.aws_iam_policy_document.sqs_queue_policy.json
}

# Create Kubernetes secret
resource "kubernetes_secret" "sqs_secrets" {
  metadata {
    name      = "hmpps-reference-data-sqs-secrets"
    namespace = var.namespace
  }

  data = {
    sqs_arn = module.hmpps_reference_data_sqs.sqs_arn
    sqs_url = module.hmpps_reference_data_sqs.sqs_id
  }
}

# Provision a Dead Letter Queue (DLQ) to store messages that
# repeatedly fail processing in the main SQS queue, allowing
# investigation and reprocessing of failed messages.
module "hmpps_reference_data_dlq" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-sqs?ref=5.1.3"

  sqs_name                  = "hmpps-reference-data-dlq"
  encrypt_sqs_kms           = true
  message_retention_seconds = 1209600

  # Tags
  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  namespace              = var.namespace
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
}
