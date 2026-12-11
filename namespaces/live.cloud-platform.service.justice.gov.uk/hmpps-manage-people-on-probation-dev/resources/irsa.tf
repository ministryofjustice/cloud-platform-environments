locals {
  sqs_queues = {
    "Digital-Prison-Services-${var.environment}-hmpps_audit_queue" = "hmpps-audit-${var.environment}",
  }

  sns_topics = {
    "cloud-platform-Digital-Prison-Services-e29fb030a51b3576dd645aa5e460e573" = "hmpps-domain-events-dev"
  }

  sns_policies = { for item in data.aws_ssm_parameter.irsa_policy_arns_sns : item.name => item.value }

  sqs_policies = { for item in data.aws_ssm_parameter.irsa_policy_arns_sqs : item.name => item.value }
}

data "aws_ssm_parameter" "irsa_policy_arns_sqs" {
  for_each = local.sqs_queues
  name     = "/${each.value}/sqs/${each.key}/irsa-policy-arn"
}

module "manage-people-on-probation-ui-service-account" {
  source                 = "github.com/ministryofjustice/cloud-platform-terraform-irsa?ref=2.1.0"
  application            = var.application
  business_unit          = var.business_unit
  eks_cluster_name       = var.eks_cluster_name
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
  is_production          = var.is_production
  namespace              = var.namespace
  team_name              = var.team_name

  service_account_name = "manage-people-on-probation-ui"
  role_policy_arns = merge(
    { elasticache = module.elasticache.irsa_policy_arn },
    local.sqs_policies
  )
}

module "manage-people-on-probation-api-service-account" {
  source                 = "github.com/ministryofjustice/cloud-platform-terraform-irsa?ref=2.1.0"
  application            = var.application
  business_unit          = var.business_unit
  eks_cluster_name       = var.eks_cluster_name
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
  is_production          = var.is_production
  namespace              = var.namespace
  team_name              = var.team_name

  service_account_name = "manage-people-on-probation-api"
  role_policy_arns = merge(
    { elasticache = module.elasticache.irsa_policy_arn },
    local.sns_policies,
    {
      sqs                       = module.supervision-appointments-sms-status-check-queue.irsa_policy_arn
      sqs_dlq                   = module.supervision-appointments-sms-status-check-dlq.irsa_policy_arn
      calendar_reminder_sqs     = module.supervision-appointments-calendar-reminder-queue.irsa_policy_arn
      calendar_reminder_sqs_dlq = module.supervision-appointments-calendar-reminder-dlq.irsa_policy_arn
    }
  )
}

module "hmpps-probation-supervision-contacts-ui-service-account" {
  source                 = "github.com/ministryofjustice/cloud-platform-terraform-irsa?ref=2.1.0"
  application            = var.application
  business_unit          = var.business_unit
  eks_cluster_name       = var.eks_cluster_name
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
  is_production          = var.is_production
  namespace              = var.namespace
  team_name              = var.team_name

  service_account_name = "hmpps-probation-supervision-contacts-ui"
  role_policy_arns = merge(
    { elasticache = module.elasticache.irsa_policy_arn },
    local.sqs_policies
  )
}

module "hmpps-probation-supervision-reminders-ui-service-account" {
  source                 = "github.com/ministryofjustice/cloud-platform-terraform-irsa?ref=2.1.0"
  application            = var.application
  business_unit          = var.business_unit
  eks_cluster_name       = var.eks_cluster_name
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
  is_production          = var.is_production
  namespace              = var.namespace
  team_name              = var.team_name

  service_account_name = "hmpps-probation-supervision-reminders-ui"
  role_policy_arns = merge(
    { elasticache = module.elasticache.irsa_policy_arn },
    local.sqs_policies
  )
}

module "hmpps-probation-supervision-early-termination-ui-service-account" {
  source                 = "github.com/ministryofjustice/cloud-platform-terraform-irsa?ref=2.1.0"
  application            = var.application
  business_unit          = var.business_unit
  eks_cluster_name       = var.eks_cluster_name
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
  is_production          = var.is_production
  namespace              = var.namespace
  team_name              = var.team_name

  service_account_name = "hmpps-probation-supervision-early-termination-ui"
  role_policy_arns = merge(
    { elasticache = module.elasticache.irsa_policy_arn },
    local.sqs_policies
  )
}

module "hmpps-probation-supervision-appointments-ui-service-account" {
  source                 = "github.com/ministryofjustice/cloud-platform-terraform-irsa?ref=2.1.0"
  application            = var.application
  business_unit          = var.business_unit
  eks_cluster_name       = var.eks_cluster_name
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
  is_production          = var.is_production
  namespace              = var.namespace
  team_name              = var.team_name

  service_account_name = "hmpps-probation-supervision-appointments-ui"
  role_policy_arns = merge(
    { elasticache = module.supervision-appointments_elasticache_redis.irsa_policy_arn },
    local.sqs_policies
  )
}

data "aws_ssm_parameter" "irsa_policy_arns_sns" {
  for_each = local.sns_topics
  name     = "/${each.value}/sns/${each.key}/irsa-policy-arn"
}