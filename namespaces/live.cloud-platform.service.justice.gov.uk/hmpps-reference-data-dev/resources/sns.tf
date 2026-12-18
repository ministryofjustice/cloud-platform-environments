/*
 * Make sure that you use the latest version of the module by changing the
 * `ref=` value in the `source` attribute to the latest version listed on the
 * releases page of this repository.
 *
 */
module "hmpps_reference_data_sns" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-sns-topic?ref=5.1.2"

  # Configuration
  topic_display_name = "hmpps-reference-data-sns"

  # Tags
  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name # also used for naming the topic
  namespace              = var.namespace
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support

  providers = {
    aws = aws.london
  }
}

# Subscribe SQS queue to SNS topic
resource "aws_sns_topic_subscription" "reference_data_subscription" {
  provider = aws.london

  topic_arn = module.hmpps_reference_data_dev_sns.topic_arn
  protocol  = "sqs"
  endpoint  = module.hmpps_reference_data_sqs.sqs_arn

  depends_on = [
    aws_sqs_queue_policy.sqs_queue_policy
  ]
}

resource "kubernetes_secret" "sns_secrets" {
  metadata {
    name      = "hmpps-reference-data-sns-topic-secrets"
    namespace = var.namespace
  }

  data = {
    topic_arn = module.hmpps_reference_data_sns.topic_arn
  }
}
