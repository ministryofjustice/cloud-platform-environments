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
      description             = "Auth client ID from Entra for suppliertest",
      recovery_window_in_days = 7,
      k8s_secret_name         = "auth-client-id-suppliertest"
    },

    "auth-client-secret" = {
      description             = "Auth client secret from Entra for suppliertest",
      recovery_window_in_days = 7,
      k8s_secret_name         = "auth-client-secret-suppliertest"
    },

    "auth-directory-url" = {
      description             = "Auth directory URL from Entra for suppliertest",
      recovery_window_in_days = 7,
      k8s_secret_name         = "auth-directory-url-suppliertest"
    },

    "api-entra-config" = {
      description = "Inquests API credentials from Entra",
      recovery_window_in_days = 7,
      k8s_secret_name         = "api-entra-config-suppliertest"
    },

    "session-secret" = {
      description             = "Express session secrets for suppliertest",
      recovery_window_in_days = 7,
      k8s_secret_name         = "session-secret-suppliertest"
    },

    "sentry-dsn" = {
      description             = "Sentry DSN for suppliertest",
      recovery_window_in_days = 7,
      k8s_secret_name         = "sentry-dsn-suppliertest"
    },

    "ecr-config" = {
      description             = "Secrets related to the ECR for suppliertest",
      recovery_window_in_days = 7,
      k8s_secret_name         = "ecr-config-suppliertest"
    },

    "kubernetes-config" = {
      description             = "Secrets related to the Kubernetes for suppliertest",
      recovery_window_in_days = 7,
      k8s_secret_name         = "kubernetes-config-suppliertest"
    },
  }
}
