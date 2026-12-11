module "supervision-packages-api-service-account" {
  source                 = "github.com/ministryofjustice/cloud-platform-terraform-irsa?ref=2.1.0"
  application            = var.application
  business_unit          = var.business_unit
  eks_cluster_name       = var.eks_cluster_name
  environment_name       = var.environment_name
  infrastructure_support = var.infrastructure_support
  is_production          = var.is_production
  namespace              = var.namespace
  team_name              = var.team_name

  service_account_name = "supervision-packages-api"
  role_policy_arns = {
    sqs = module.supervision-packages-api-queue.irsa_policy_arn
    s3  = data.kubernetes_secret.export_bucket.data.irsa_policy_arn
  }
}
