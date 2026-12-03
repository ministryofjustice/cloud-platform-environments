resource "aws_sns_topic_subscription" "calculate-release-dates-and-delius-queue-subscription" {
  topic_arn = data.aws_sns_topic.hmpps-domain-events.arn
  protocol  = "sqs"
  endpoint  = module.calculate-release-dates-and-delius-queue.sqs_arn
  filter_policy = jsonencode({
    eventType = [] # TODO add event type filter e.g ["prison.case-note.published"]
  })
}

module "calculate-release-dates-and-delius-queue" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-sqs?ref=5.1.3"

  # Queue configuration
  sqs_name = "calculate-release-dates-and-delius-queue"
  redrive_policy = jsonencode({
    deadLetterTargetArn = module.calculate-release-dates-and-delius-dlq.sqs_arn
    maxReceiveCount     = 3
  })

  # Tags
  application            = "calculate-release-dates-and-delius"
  business_unit          = var.business_unit
  environment_name       = var.environment_name
  infrastructure_support = var.infrastructure_support
  is_production          = var.is_production
  namespace              = var.namespace
  team_name              = var.team_name
}

resource "aws_sqs_queue_policy" "calculate-release-dates-and-delius-queue-policy" {
  queue_url = module.calculate-release-dates-and-delius-queue.sqs_id
  policy    = data.aws_iam_policy_document.sqs_queue_policy_document.json
}

module "calculate-release-dates-and-delius-dlq" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-sqs?ref=5.1.3"

  # Queue configuration
  sqs_name                  = "calculate-release-dates-and-delius-dlq"
  message_retention_seconds = 7 * 24 * 3600 # 1 week

  # Tags
  application            = "calculate-release-dates-and-delius"
  business_unit          = var.business_unit
  environment_name       = var.environment_name
  infrastructure_support = var.infrastructure_support
  is_production          = var.is_production
  namespace              = var.namespace
  team_name              = var.team_name
}

resource "aws_sqs_queue_policy" "calculate-release-dates-and-delius-dlq-policy" {
  queue_url = module.calculate-release-dates-and-delius-dlq.sqs_id
  policy    = data.aws_iam_policy_document.sqs_queue_policy_document.json
}

resource "kubernetes_secret" "calculate-release-dates-and-delius-queue-secret" {
  metadata {
    name      = "calculate-release-dates-and-delius-queue"
    namespace = var.namespace
  }
  data = {
    QUEUE_NAME = module.calculate-release-dates-and-delius-queue.sqs_name
  }
}

module "calculate-release-dates-and-delius-service-account" {
  source                 = "github.com/ministryofjustice/cloud-platform-terraform-irsa?ref=2.1.0"
  application            = var.application
  business_unit          = var.business_unit
  eks_cluster_name       = var.eks_cluster_name
  environment_name       = var.environment_name
  infrastructure_support = var.infrastructure_support
  is_production          = var.is_production
  namespace              = var.namespace
  team_name              = var.team_name

  service_account_name = "calculate-release-dates-and-delius"
  role_policy_arns     = { sqs = module.calculate-release-dates-and-delius-queue.irsa_policy_arn }
}
