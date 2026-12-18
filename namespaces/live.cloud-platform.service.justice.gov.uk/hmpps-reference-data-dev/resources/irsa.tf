module "irsa" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-irsa?ref=2.1.0"

  # EKS config
  eks_cluster_name     = var.eks_cluster_name
  service_account_name = "${var.team_name}-${var.environment}"

  # IRSA configuration
  role_policy_arns = {
    sns = module.hmpps_reference_data_dev_sns.irsa_policy_arn
    sqs = module.hmpps_reference_data_sqs.irsa_policy_arn
  }

  # Tags
  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  namespace              = var.namespace
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
}
