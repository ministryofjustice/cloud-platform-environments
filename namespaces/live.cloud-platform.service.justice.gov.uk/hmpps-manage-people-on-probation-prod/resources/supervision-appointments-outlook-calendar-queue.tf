resource "aws_sns_topic_subscription" "supervision-appointments-outlook-calendar-event-queue-subscription" {
  topic_arn = data.aws_sns_topic.hmpps-domain-events.arn
  protocol  = "sqs"
  endpoint  = module.supervision-appointments-outlook-calendar-event-queue.sqs_arn
  filter_policy = jsonencode({
    eventType = [
      "probation.appointment.outlook-calendar-reminder",
    ]
  })
}

module "supervision-appointments-outlook-calendar-event-queue" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-sqs?ref=5.1.2"

  # Queue configuration
  sqs_name = "supervision-appts-outlook-calendar-event"
  redrive_policy = jsonencode({
    deadLetterTargetArn = module.supervision-appointments-outlook-calendar-event-dlq.sqs_arn
    maxReceiveCount     = 3
  })

  # Tags
  application            = "hmpps-probation-supervision-appointments-api"
  business_unit          = var.business_unit
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
  is_production          = var.is_production
  namespace              = var.namespace
  team_name              = var.team_name
}

resource "aws_sqs_queue_policy" "supervision-appointments-outlook-calendar-event-queue-policy" {
  queue_url = module.supervision-appointments-outlook-calendar-event-queue.sqs_id
  policy    = data.aws_iam_policy_document.sqs_queue_policy_document.json
}

module "supervision-appointments-outlook-calendar-event-dlq" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-sqs?ref=5.1.2"

  # Queue configuration
  sqs_name                  = "supervision-appts-outlook-calendar-event-dlq"
  message_retention_seconds = 7 * 24 * 3600 # 1 week

  # Tags
  application            = "hmpps-probation-supervision-appointments-api"
  business_unit          = var.business_unit
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
  is_production          = var.is_production
  namespace              = var.namespace
  team_name              = var.team_name
}

resource "aws_sqs_queue_policy" "supervision-appointments-outlook-calendar-event-dlq-policy" {
  queue_url = module.supervision-appointments-outlook-calendar-event-dlq.sqs_id
  policy    = data.aws_iam_policy_document.sqs_queue_policy_document.json
}

resource "kubernetes_secret" "supervision-appointments-outlook-calendar-event-queue-secret" {
  metadata {
    name      = "supervision-appointments-outlook-calendar-event-queue"
    namespace = var.namespace
  }
  data = {
    QUEUE_NAME = module.supervision-appointments-outlook-calendar-event-queue.sqs_name
  }
}

resource "kubernetes_secret" "supervision-appointments-outlook-calendar-event-dlq-secret" {
  metadata {
    name      = "supervision-appointments-outlook-calendar-event-dlq"
    namespace = var.namespace
  }
  data = {
    QUEUE_NAME = module.supervision-appointments-outlook-calendar-event-dlq.sqs_name
  }
}