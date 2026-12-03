module "hmpps-public-protection-in-prisons-api" {
  source                     = "github.com/ministryofjustice/cloud-platform-terraform-hmpps-template?ref=1.3.0"
  force_rotate_token         = true
  custom_token_rotation_date = "2026-03-20"
  github_repo                = "hmpps-public-protection-in-prisons-api"
  application                = "hmpps-public-protection-in-prisons-api"
  github_team                = "hmpps-public-protection-in-prisons-devs"
  environment = var.environment # Should match environment name used in helm values file e.g. values-dev.yaml
  reviewer_teams = ["hmpps-public-protection-in-prisons-devs", "hmpps-public-protection-in-prisons-live"]
  # Optional team that should review deployments to this environment.
  #selected_branch_patterns      = ["main", "release/*", "feature/*"]
  #protected_branches_only       = true # Optional, defaults to true unless selected_branch_patterns is set
  is_production              = var.is_production
  application_insights_instance = "dev" # Either "dev", "preprod" or "prod"
  source_template_repo       = "hmpps-template-kotlin"
  github_token               = var.github_token
  namespace                  = var.namespace
  kubernetes_cluster         = var.kubernetes_cluster
  # enable_ecr is required only ONCE per Github repository.
  # Recommendation: `enable_ecr = true` on your initial namespace (eg dev)
  #                 `enable_ecr = false` (or comment it out) on others
  enable_ecr                 = true #SET THIS TO FALSE IF CREATING ANOTHER hmpps-public-protection-in-prisons-[preprod|prod] NAMESPACE.
}

module "hmpps-public-protection-in-prisons-ui" {
  source                     = "github.com/ministryofjustice/cloud-platform-terraform-hmpps-template?ref=1.3.0"
  force_rotate_token         = true
  custom_token_rotation_date = "2026-03-20"
  github_repo                = "hmpps-public-protection-in-prisons-ui"
  application                = "hmpps-public-protection-in-prisons-ui"
  github_team                = "hmpps-public-protection-in-prisons-devs"
  environment                = var.environment
  # Should match environment name used in helm values file e.g. values-dev.yaml
  #reviewer_teams                = ["hmpps-dev-team-1", "hmpps-dev-team-2"] # Optional team that should review deployments to this environment.
  #selected_branch_patterns      = ["main", "release/*", "feature/*"] # Optional
  #protected_branches_only       = true # Optional, defaults to true unless selected_branch_patterns is set
  is_production              = var.is_production
  application_insights_instance = "dev" # Either "dev", "preprod" or "prod"
  source_template_repo       = "hmpps-template-typescript"
  github_token               = var.github_token
  namespace                  = var.namespace
  kubernetes_cluster         = var.kubernetes_cluster
  # enable_ecr is required only ONCE per Github repository. 
  # Recommendation: `enable_ecr = true` on your initial namespace (eg dev)
  #                 `enable_ecr = false` (or comment it out) on others
  enable_ecr                 = true
}

