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
      description             = "Auth client ID from Entra for UAT",
      recovery_window_in_days = 7,
      k8s_secret_name         = "auth-client-id-uat"
    },

    "auth-client-secret" = {
      description             = "Auth client secret from Entra for UAT",
      recovery_window_in_days = 7,
      k8s_secret_name         = "auth-client-secret-uat"
    },

    "auth-directory-url" = {
      description             = "Auth directory URL from Entra for UAT",
      recovery_window_in_days = 7,
      k8s_secret_name         = "auth-directory-url-uat"
    },

    "decide_api_base_url" = {
      description             = "Civil Decide API base URL for UAT",
      recovery_window_in_days = 7,
      k8s_secret_name         = "decide-api-base-url-uat"
    },

    "decide_api_auth_scope" = {
      description             = "Auth scope for integration with Civil Decide API for UAT",
      recovery_window_in_days = 7,
      k8s_secret_name         = "decide-api-auth-scope-uat"
    },

    "refuse_email_template_id" = {
      description             = "Refuse Decision Template ID for UAT",
      recovery_window_in_days = 7,
      k8s_secret_name         = "refuse-email-template-id-uat"
    },

    "pa_grant_email_template_id" = {
      description             = "Prior Authority Grant Decision Template ID for UAT",
      recovery_window_in_days = 7,
      k8s_secret_name         = "pa-grant-email-template-id-uat"
    },

    "pa_refuse_email_template_id" = {
      description             = "Prior Authority Refuse Decision Template ID for UAT",
      recovery_window_in_days = 7,
      k8s_secret_name         = "pa-refuse-email-template-id-uat"
    },

    "pa_disbursement_refuse_email_template_id" = {
      description             = "Prior Authority Disbursement Refuse Decision Template ID for UAT",
      recovery_window_in_days = 7,
      k8s_secret_name         = "pa-disbursement-refuse-email-template-id-uat"
    },
  }
}
