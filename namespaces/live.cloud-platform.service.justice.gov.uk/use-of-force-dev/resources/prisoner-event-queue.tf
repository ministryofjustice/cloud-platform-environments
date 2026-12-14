# Prisoner merge events for Use of Force (IR-2238).
# hmpps-uof-data-api listens to this queue and moves reports from the removed prison number to the retained one.

data "aws_ssm_parameter" "hmpps-domain-events-topic-arn" {
  name = "/hmpps-domain-events-${var.deployment_environment}/topic-arn"
}

resource "aws_sns_topic_subscription" "prisoner_event_queue_subscription" {
  topic_arn = data.aws_ssm_parameter.hmpps-domain-events-topic-arn.value
  protocol  = "sqs"
  endpoint  = module.prisoner_event_queue.sqs_arn
  filter_policy = jsonencode({
    eventType = [
      "prison-offender-events.prisoner.merged",
    ]
  })
}

module "prisoner_event_queue" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-sqs?ref=5.1.3"

  sqs_name                  = "prisoner_event_queue"
  encrypt_sqs_kms           = "true"
  message_retention_seconds = 1209600

  redrive_policy = jsonencode({
    deadLetterTargetArn = module.prisoner_event_dlq.sqs_arn
    maxReceiveCount     = 3
  })

  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = "use-of-force" # used in the queue name, which cannot contain spaces, so set here rather than from var.team_name
  namespace              = var.namespace
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
}

data "aws_iam_policy_document" "prisoner_event_queue_policy" {
  policy_id = "${module.prisoner_event_queue.sqs_arn}/SQSDefaultPolicy"

  statement {
    effect = "Allow"
    principals {
      type        = "AWS"
      identifiers = ["*"]
    }
    resources = [module.prisoner_event_queue.sqs_arn]
    actions   = ["SQS:SendMessage"]
    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [data.aws_ssm_parameter.hmpps-domain-events-topic-arn.value]
    }
  }
}

resource "aws_sqs_queue_policy" "prisoner_event_queue_policy" {
  queue_url = module.prisoner_event_queue.sqs_id
  policy    = data.aws_iam_policy_document.prisoner_event_queue_policy.json
}

module "prisoner_event_dlq" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-sqs?ref=5.1.3"

  sqs_name                  = "prisoner_event_dlq"
  encrypt_sqs_kms           = "true"
  message_retention_seconds = 1209600

  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = "use-of-force" # used in the queue name, which cannot contain spaces, so set here rather than from var.team_name
  namespace              = var.namespace
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
}

resource "kubernetes_secret" "prisoner_event_queue" {
  metadata {
    name      = "sqs-prisoner-event-queue-secret"
    namespace = var.namespace
  }

  data = {
    sqs_queue_url  = module.prisoner_event_queue.sqs_id
    sqs_queue_arn  = module.prisoner_event_queue.sqs_arn
    sqs_queue_name = module.prisoner_event_queue.sqs_name
  }
}

resource "kubernetes_secret" "prisoner_event_dlq" {
  metadata {
    name      = "sqs-prisoner-event-dlq-secret"
    namespace = var.namespace
  }

  data = {
    sqs_queue_url  = module.prisoner_event_dlq.sqs_id
    sqs_queue_arn  = module.prisoner_event_dlq.sqs_arn
    sqs_queue_name = module.prisoner_event_dlq.sqs_name
  }
}

# Service account for hmpps-uof-data-api, which runs the listener. The front end keeps its own
# "use-of-force" service account (irsa.tf) and gets no access to these queues.
module "hmpps_uof_data_api_irsa" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-irsa?ref=2.1.0"

  eks_cluster_name     = var.eks_cluster_name
  service_account_name = "hmpps-uof-data-api"
  namespace            = var.namespace

  role_policy_arns = {
    prisoner_event_queue = module.prisoner_event_queue.irsa_policy_arn
    prisoner_event_dlq   = module.prisoner_event_dlq.irsa_policy_arn
  }

  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  environment_name       = var.environment-name
  infrastructure_support = var.infrastructure_support
}
