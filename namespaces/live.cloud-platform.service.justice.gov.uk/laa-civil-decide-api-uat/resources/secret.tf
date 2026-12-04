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
      description             = "API key for GOV Notify for UAT",
      recovery_window_in_days = 7,
      k8s_secret_name         = "gov-notify-api-key-uat"
    },
    "pda-authorization-token" = {
      description             = "API Key for PDA UAT environment",
      recovery_window_in_days = 7,
      k8s_secret_name         = "pda-authorization-token-uat"
    },
    "base_url_map" = {
      description             = "API Base URL Map for UAT",
      recovery_window_in_days = 7,
      k8s_secret_name         = "base-url-map-uat"
    },
    "allow-auto-grant" = {
      description             = "Flag for allowing autogrant within the API for UAT",
      recovery_window_in_days = 7,
      k8s_secret_name         = "allow-auto-grant-uat"
    },
    "api-entra-auth-config" = {
      description             = "API Entra Configuration for UAT",
      recovery_window_in_days = 7,
      k8s_secret_name         = "api-entra-auth-config-uat"
    },
    "ads-auth-config" = {
      description             = "ADS Auth Configuration for UAT",
      recovery_window_in_days = 7,
      k8s_secret_name         = "ads-auth-config-uat"
    },
    "grant_email_template_id" = {
      description             = "Template ID for sending grant emails for UAT",
      recovery_window_in_days = 7,
      k8s_secret_name         = "grant-email-template-id-uat"
    },
    "email_template_ids" = {
      description             = "Template IDs for sending emails for UAT",
      recovery_window_in_days = 7,
      k8s_secret_name         = "email-template-ids-uat"
    },
    "slack-webhook-url" = {
      description             = "Slack webhook URL for Prometheus alerts to #laa-civil-decide-alerts-uat (UAT)",
      recovery_window_in_days = 7,
      k8s_secret_name         = "slack-webhook-url-alerts"
    },
  }
}
