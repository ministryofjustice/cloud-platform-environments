module "irsa" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-irsa?ref=2.1.0"

  # EKS configuration
  eks_cluster_name = var.eks_cluster_name

  # IRSA configuration: service account used by the IP tracing test app
  service_account_name = "ip-tracing-test-app"
  namespace            = var.namespace # this is also used as a tag

  role_policy_arns = {
    sqs             = module.sqs.irsa_policy_arn
    s3              = module.s3_bucket.irsa_policy_arn
    secrets_manager = module.secrets_manager.irsa_policy_arn
  }

  # Tags
  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
}
