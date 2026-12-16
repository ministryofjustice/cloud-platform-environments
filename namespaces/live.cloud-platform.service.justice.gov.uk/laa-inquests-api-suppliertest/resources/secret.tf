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
      description             = "GovNotify API key for suppliertest",
      recovery_window_in_days = 7,
      k8s_secret_name         = "gov-notify-api-key-suppliertest"
    },
    "gov-notify-template-ids" = {
      description             = "GovNotify email template IDs for suppliertest",
      recovery_window_in_days = 7,
      k8s_secret_name         = "gov-notify-template-ids-suppliertest"
    },
    "gov-notify-callback-bearer-token" = {
      description             = "GovNotify callback bearer token for suppliertest",
      recovery_window_in_days = 7,
      k8s_secret_name         = "gov-notify-callback-bearer-token-suppliertest"
    },
    "sds-config" = {
      description             = "Secrets related to Secure Document Storage",
      recovery_window_in_days = 7,
      k8s_secret_name         = "sds-config-suppliertest"
    },
    "entra-config" = {
      description = "API application details from Entra"
      recovery_window_in_days = 7,
      k8s_secret_name         = "entra-api-config-suppliertest"
    },
    "rds-config" = {
      description             = "Secrets related to the RDS for suppliertest",
      recovery_window_in_days = 7,
      k8s_secret_name         = "rds-config-suppliertest"
    },
    "provider-details-api-config" = {
      description             = "Secrets related to the Provider Details API for suppliertest",
      recovery_window_in_days = 7,
      k8s_secret_name         = "provider-details-api-config-suppliertest"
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
    "sentry-dsn" = {
      description             = "Sentry DSN for suppliertest",
      recovery_window_in_days = 7,
      k8s_secret_name         = "sentry-dsn-suppliertest"
    },
  }
}
