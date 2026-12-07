# Values are populated in AWS Secrets Manager after apply, not in Terraform.
module "secrets_manager_multiple_secrets" {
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
    "entra-oauth2-proxy" = {
      description             = "Entra ID OAuth2 client details for Welcome to OCTO (client-id, client-secret)"
      recovery_window_in_days = 0
      k8s_secret_name         = "entra-oauth2-proxy"
    },
    "oauth2-proxy-cookie-secret" = {
      description             = "Welcome to OCTO oauth2-proxy cookie signing secret"
      recovery_window_in_days = 0
      k8s_secret_name         = "oauth2-proxy-cookie-secret"
    },
  }
}
