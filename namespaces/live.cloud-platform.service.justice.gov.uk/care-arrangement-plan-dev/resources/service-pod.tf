module "irsa" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-irsa?ref=2.1.0"

  eks_cluster_name     = var.eks_cluster_name
  service_account_name = "care-arrangement-plan-service-pod"
  namespace            = var.namespace

  role_policy_arns = {
    dynamodb_arrangements = module.cap_dynamodb_arrangements.irsa_policy_arn
    dynamodb_plans        = module.cap_dynamodb_plans.irsa_policy_arn
    dynamodb_pdfs         = module.cap_dynamodb_pdfs.irsa_policy_arn
  }

  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
}

module "service_pod" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-service-pod?ref=1.3.0"

  namespace            = var.namespace
  service_account_name = module.irsa.service_account.name
}