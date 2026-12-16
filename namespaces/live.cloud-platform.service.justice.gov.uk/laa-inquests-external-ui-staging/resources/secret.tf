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
    "auth-client-id" = {
      description             = "Auth client ID from Entra for staging",
      recovery_window_in_days = 7,
      k8s_secret_name         = "auth-client-id-staging"
    },

    "auth-client-secret" = {
      description             = "Auth client secret from Entra for staging",
      recovery_window_in_days = 7,
      k8s_secret_name         = "auth-client-secret-staging"
    },

    "auth-directory-url" = {
      description             = "Auth directory URL from Entra for staging",
      recovery_window_in_days = 7,
      k8s_secret_name         = "auth-directory-url-staging"
    },

    "api-entra-config" = {
      description = "Inquests API credentials from Entra",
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
    },

    "ecr-config" = {
      description             = "Secrets related to the ECR for staging",
      recovery_window_in_days = 7,
      k8s_secret_name         = "ecr-config-staging"
    },

    "kubernetes-config" = {
      description             = "Secrets related to the Kubernetes for staging",
      recovery_window_in_days = 7,
      k8s_secret_name         = "kubernetes-config-staging"
    },
  }
}
