module "irsa" {
  source               = "github.com/ministryofjustice/cloud-platform-terraform-irsa?ref=2.1.0"
  eks_cluster_name     = var.eks_cluster_name
  service_account_name = var.application
  namespace            = var.namespace

  role_policy_arns = {
    editor_rds       = module.editor-rds-instance.irsa_policy_arn
    metadata_api_rds = module.metadata-api-rds-instance.irsa_policy_arn
  }

  # Tags
  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
}