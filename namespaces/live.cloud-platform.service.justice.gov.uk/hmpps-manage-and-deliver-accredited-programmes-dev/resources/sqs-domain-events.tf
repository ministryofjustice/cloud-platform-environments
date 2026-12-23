module "hmpps_mandd_events_queue" {

  source = "github.com/ministryofjustice/cloud-platform-terraform-sqs?ref=5.1.2"

  sqs_name = "hmpps_mandd_events_queue"
  visibility_timeout_seconds  = 600
  redrive_policy = jsonencode({
    deadLetterTargetArn = module.hmpps_mandd_events_dlq.sqs_arn
    maxReceiveCount     = 3
  })

  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  namespace              = var.namespace
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support

  providers = {
    aws = aws.london
  }
}

resource "aws_sqs_queue_policy" "hmpps_manage_and_deliver_domain_events_queue_policy" {
  queue_url = module.hmpps_mandd_events_queue.sqs_id
  policy    = data.aws_iam_policy_document.sqs_queue_policy_document.json
}

module "hmpps_mandd_events_dlq" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-sqs?ref=5.1.2"

  sqs_name = "hmpps_mandd_events_dlq"
  message_retention_seconds = 7 * 24 * 3600 # 1 week
  visibility_timeout_seconds  = 120

  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  namespace              = var.namespace
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support

  providers = {
    aws = aws.london
  }
}

resource "aws_sns_topic_subscription" "hmpps_manage_and_deliver_domain_events_subscription" {
  topic_arn = data.aws_ssm_parameter.hmpps-domain-events-topic-arn.value
  protocol  = "sqs"
  endpoint  = module.hmpps_mandd_events_queue.sqs_arn
  filter_policy = jsonencode({
    eventType = [
      "accredited-programmes-manage-and-deliver.referral.details-updated",
      "accredited-programmes-manage-and-deliver.facilitator.names-updated",
      "interventions.community-referral.created",
      "interventions.community-referral.imported",
      "probation-case.licence-condition.created",
      "probation-case.merge.completed",
      "probation-case.requirement.created",
      "probation-case.sentence.deleted",
      "probation-case.unmerge.completed"
    ]
  })
}


resource "kubernetes_secret" "hmpps_manage_and_deliver_domain_events_queue_secret" {
  metadata {
    name      = "sqs-domain-events-secret"
    namespace = var.namespace
  }

  data = {
    queue_url  = module.hmpps_mandd_events_queue.sqs_id
    queue_arn  = module.hmpps_mandd_events_queue.sqs_arn
    queue_name = module.hmpps_mandd_events_queue.sqs_name
  }
}

resource "kubernetes_secret" "hmpps_manage_and_deliver_domain_events_queue_secret_dlq" {
  metadata {
    name      = "sqs-domain-events-dlq-secret"
    namespace = var.namespace
  }

  data = {
    queue_url  = module.hmpps_mandd_events_dlq.sqs_id
    queue_arn  = module.hmpps_mandd_events_dlq.sqs_arn
    queue_name = module.hmpps_mandd_events_dlq.sqs_name
  }
}