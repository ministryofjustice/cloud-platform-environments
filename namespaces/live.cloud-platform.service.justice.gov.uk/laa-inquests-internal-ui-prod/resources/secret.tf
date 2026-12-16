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
      description             = "Auth client ID from Entra for prod",
      recovery_window_in_days = 7,
      k8s_secret_name         = "auth-client-id-prod"
    },

    "auth-client-secret" = {
      description             = "Auth client secret from Entra for prod",
      recovery_window_in_days = 7,
      k8s_secret_name         = "auth-client-secret-prod"
    },

    "auth-directory-url" = {
      description             = "Auth directory URL from Entra for prod",
      recovery_window_in_days = 7,
      k8s_secret_name         = "auth-directory-url-prod"
    },

    "api-entra-config" = {
      description = "Inquests API credentials from Entra",
      recovery_window_in_days = 7,
      k8s_secret_name         = "api-entra-config-prod"
    },

    "session-secret" = {
      description             = "Express session secrets for prod",
      recovery_window_in_days = 7,
      k8s_secret_name         = "session-secret-prod"
    }

    "slack-webhook" = {
      description             = "Contains the slack webhook url to send notifications",
      recovery_window_in_days = 7,
      k8s_secret_name         = "laa-inquests-internal-ui-slack-webhook"
    },

    "sentry-dsn" = {
      description             = "Sentry DSN for prod",
      recovery_window_in_days = 7,
      k8s_secret_name         = "sentry-dsn-prod"
    },

    "ecr-config" = {
      description             = "Secrets related to the ECR for prod",
      recovery_window_in_days = 7,
      k8s_secret_name         = "ecr-config-prod"
    },

    "kubernetes-config" = {
      description             = "Secrets related to the Kubernetes for prod",
      recovery_window_in_days = 7,
      k8s_secret_name         = "kubernetes-config-prod"
    },
  }
}
