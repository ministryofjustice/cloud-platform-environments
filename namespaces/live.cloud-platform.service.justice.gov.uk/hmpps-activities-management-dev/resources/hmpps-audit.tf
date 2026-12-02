module "ui_irsa" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-irsa?ref=2.1.0"

  eks_cluster_name     = var.eks_cluster_name
  namespace            = var.namespace
  service_account_name = "hmpps-activities-management-ui"
  role_policy_arns = {
    audit_queue = data.aws_ssm_parameter.irsa_policy_arns_sqs["Digital-Prison-Services-dev-hmpps_audit_queue"].value
  }

  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
}
