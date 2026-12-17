resource "aws_sns_topic_subscription" "cpr_match_updated_subscription" {
  provider  = aws.london
  topic_arn = data.aws_ssm_parameter.hmpps-domain-events-topic-arn.value
  protocol  = "sqs"
  endpoint  = module.cpr-match-updated-queue.sqs_arn

  filter_policy = jsonencode({
    eventType = ["core-person-record.match.updated"]
  })
}

module "cpr-match-updated-queue" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-sqs?ref=5.1.3"

  sqs_name                   = "cpr-match-updated-queue"
  encrypt_sqs_kms            = "true"
  message_retention_seconds  = 1209600
  visibility_timeout_seconds = 120

  redrive_policy = jsonencode({
    deadLetterTargetArn = module.cpr-match-updated-dlq.sqs_arn
    maxReceiveCount     = 3
  })


  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  namespace              = var.namespace
  environment_name       = var.environment-name
  infrastructure_support = var.infrastructure_support

  providers = {
    aws = aws.london
  }
}

data "aws_iam_policy_document" "cpr_match_updated_sqs_queue_policy_document" {
  statement {
    sid     = "CprMatchUpdatedEventsToQueue"
    effect  = "Allow"
    actions = ["sqs:SendMessage"]

    principals {
      type        = "Service"
      identifiers = ["sns.amazonaws.com"]
    }

    condition {
      variable = "aws:SourceArn"
      test     = "ArnEquals"
      values   = [data.aws_ssm_parameter.hmpps-domain-events-topic-arn.value]
    }

    resources = [module.cpr-match-updated-queue.sqs_arn]
  }
}

resource "aws_sqs_queue_policy" "cpr_match_updated_queue_policy" {
  provider  = aws.london
  queue_url = module.cpr-match-updated-queue.sqs_id
  policy    = data.aws_iam_policy_document.cpr_match_updated_sqs_queue_policy_document.json
}

module "cpr-match-updated-dlq" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-sqs?ref=5.1.3"

  sqs_name                  = "cpr-match-updated-dlq"
  encrypt_sqs_kms           = "true"
  message_retention_seconds = 1209600

  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  namespace              = var.namespace
  environment_name       = var.environment-name
  infrastructure_support = var.infrastructure_support

  providers = {
    aws = aws.london
  }
}

resource "kubernetes_secret" "cpr-match-updated-queue-secret" {
  metadata {
    name      = "cpr-match-updated-queue-credentials"
    namespace = var.namespace
  }

  data = {
    sqs_id   = module.cpr-match-updated-queue.sqs_id
    sqs_arn  = module.cpr-match-updated-queue.sqs_arn
    sqs_name = module.cpr-match-updated-queue.sqs_name
  }
}

resource "kubernetes_secret" "cpr-match-updated-dlq-secret" {
  metadata {
    name      = "cpr-match-updated-dlq-credentials"
    namespace = var.namespace
  }

  data = {
    sqs_id   = module.cpr-match-updated-dlq.sqs_id
    sqs_arn  = module.cpr-match-updated-dlq.sqs_arn
    sqs_name = module.cpr-match-updated-dlq.sqs_name
  }
}
