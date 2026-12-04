module "hmpps_template_kotlin" {
  source                        = "github.com/ministryofjustice/cloud-platform-terraform-hmpps-template?ref=1.2.1"
  force_rotate_token = true
  custom_token_rotation_date = "2026-03-20"
  github_repo                   = "hmpps-prison-non-operational-archive-api"
  application                   = "hmpps-prison-non-operational-archive-api"
  github_team                   = "hmpps-prison-visits-booking-devs" #//TODO DO WE NEED TO SET A NEW TEAM UP FOR THIS PRODUCT/PROJECT?
  environment                   = var.environment # Should match environment name used in helm values file e.g. values-dev.yaml
  is_production                 = var.is_production
  reviewer_teams                = ["hmpps-prison-visits-booking-devs"]
  selected_branch_patterns      = ["main", "**/**", "**"]
  application_insights_instance = "dev" # Either "dev", "preprod" or "prod"
  source_template_repo          = "hmpps-template-kotlin"
  github_token                  = var.github_token
  namespace                     = var.namespace
  kubernetes_cluster            = var.kubernetes_cluster
}
