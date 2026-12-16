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
    "gov-notify-api-key" = {
      description             = "GovNotify API key for dev",
      recovery_window_in_days = 7,
      k8s_secret_name         = "gov-notify-api-key-dev"
    },
    "gov-notify-template-ids" = {
      description             = "GovNotify email template IDs for dev",
      recovery_window_in_days = 7,
      k8s_secret_name         = "gov-notify-template-ids-dev"
    },
    "gov-notify-callback-bearer-token" = {
      description             = "GovNotify callback bearer token for dev",
      recovery_window_in_days = 7,
      k8s_secret_name         = "gov-notify-callback-bearer-token-dev"
    },
    "sds-config" = {
      description             = "Secrets related to Secure Document Storage",
      recovery_window_in_days = 7,
      k8s_secret_name         = "sds-config-dev"
    },
    "entra-config" = {
      description = "API application details from Entra"
      recovery_window_in_days = 7,
      k8s_secret_name         = "entra-api-config-dev"
    },
    "rds-config" = {
      description             = "Secrets related to the RDS for dev",
      recovery_window_in_days = 7,
      k8s_secret_name         = "rds-config-dev"
    },
    "provider-details-api-config" = {
      description             = "Secrets related to the Provider Details API for dev",
      recovery_window_in_days = 7,
      k8s_secret_name         = "provider-details-api-config-dev"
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
    "sentry-dsn" = {
      description             = "Sentry DSN for PROD",
      recovery_window_in_days = 7,
      k8s_secret_name         = "sentry-dsn-prod"
    },
  }
}
