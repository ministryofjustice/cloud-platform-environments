locals {
  # No shared audit queue; restore-test uses its own sink queue (audit-queue.tf)
  sqs_queues   = {}
  sqs_policies = { for item in data.aws_ssm_parameter.irsa_policy_arns_sqs : item.name => item.value }
}

module "irsa" {
  source               = "github.com/ministryofjustice/cloud-platform-terraform-irsa?ref=2.1.0"
  eks_cluster_name     = var.eks_cluster_name
  namespace            = var.namespace
  service_account_name = "hmpps-arns-assessment-platform-service-account"
  role_policy_arns = merge(
    {
      arns_coordinator_queue         = module.arns_coordinator_queue.irsa_policy_arn
      arns_coordinator_dlq           = module.arns_coordinator_dead_letter_queue.irsa_policy_arn
      hmpps_arns_restore_test_audit_sink = module.hmpps_arns_restore_test_audit_sink.irsa_policy_arn
    },
    local.sqs_policies
  )
  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
}

data "aws_ssm_parameter" "irsa_policy_arns_sqs" {
  for_each = local.sqs_queues
  name     = "/${each.value}/sqs/${each.key}/irsa-policy-arn"
}

resource "kubernetes_secret" "irsa" {
  metadata {
    name      = "irsa-output"
    namespace = var.namespace
  }
  data = {
    role           = module.irsa.role_name
    serviceaccount = module.irsa.service_account.name
    rolearn        = module.irsa.role_arn
  }
}
