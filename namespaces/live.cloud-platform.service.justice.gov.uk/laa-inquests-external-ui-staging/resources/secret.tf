module "secrets_manager" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-secrets-manager?ref=3.0.7"
  team_name              = var.team_name
  application            = var.application
  business_unit          = var.business_unit
  is_production          = var.is_production
  namespace              = var.namespace
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
  eks_cluster_name       = var.eks_cluster_name

  secrets = {
    "entra-config" = {
      description             = "External UI credentials from Entra for staging",
      recovery_window_in_days = 7,
      k8s_secret_name         = "entra-config-staging"
    },

    "api-entra-config" = {
      description = "Inquests API credentials from Entra for staging",
      recovery_window_in_days = 7,
      k8s_secret_name         = "api-entra-config-staging"
    },

    "session-secret" = {
      description             = "Express session secrets for staging",
      recovery_window_in_days = 7,
      k8s_secret_name         = "session-secret-staging"
    },

    "sentry-dsn" = {
      description             = "Sentry DSN for staging",
      recovery_window_in_days = 7,
      k8s_secret_name         = "sentry-dsn-staging"
    }
  }
}
