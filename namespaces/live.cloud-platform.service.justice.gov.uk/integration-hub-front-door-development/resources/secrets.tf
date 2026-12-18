# Values are populated in AWS Secrets Manager after apply, not in Terraform.
module "front_door_secrets" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-secrets-manager?ref=3.0.7"

  providers = {
    aws = aws.london
  }

  team_name              = var.team_name
  application            = var.application
  business_unit          = var.business_unit
  is_production          = var.is_production
  namespace              = var.namespace
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
  eks_cluster_name       = var.eks_cluster_name

  secrets = {
    "entra-auth" = {
      description             = "Microsoft Entra sign-in credentials and Django signing key for Integration Hub Front Door"
      recovery_window_in_days = 7
      k8s_secret_name         = "entra-auth"
    }
  }
}
