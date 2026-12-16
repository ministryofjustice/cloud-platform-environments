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
      description             = "Auth client ID from Entra for dev",
      recovery_window_in_days = 7,
      k8s_secret_name         = "auth-client-id-dev"
    },

    "auth-client-secret" = {
      description             = "Auth client secret from Entra for dev",
      recovery_window_in_days = 7,
      k8s_secret_name         = "auth-client-secret-dev"
    },

    "auth-directory-url" = {
      description             = "Auth directory URL from Entra for dev",
      recovery_window_in_days = 7,
      k8s_secret_name         = "auth-directory-url-dev"
    },

    "api-entra-config" = {
      description = "Inquests API credentials from Entra",
      recovery_window_in_days = 7,
      k8s_secret_name         = "api-entra-config-dev"
    },

    "session-secret" = {
      description             = "Express session secrets for dev",
      recovery_window_in_days = 7,
      k8s_secret_name         = "session-secret-dev"
    },

    "sentry-dsn" = {
      description             = "Sentry DSN for dev",
      recovery_window_in_days = 7,
      k8s_secret_name         = "sentry-dsn-dev"
    },

    "ecr-config" = {
      description             = "Secrets related to the ECR for dev",
      recovery_window_in_days = 7,
      k8s_secret_name         = "ecr-config-dev"
    },

    "kubernetes-config" = {
      description             = "Secrets related to the Kubernetes for dev",
      recovery_window_in_days = 7,
      k8s_secret_name         = "kubernetes-config-dev"
    },

  }
}
