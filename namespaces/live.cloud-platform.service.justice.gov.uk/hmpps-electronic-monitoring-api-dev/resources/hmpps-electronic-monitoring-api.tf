module "hmpps_template_kotlin" {
  source                        = "github.com/ministryofjustice/cloud-platform-terraform-hmpps-template?ref=1.3.0"
  github_repo                   = "hmpps-electronic-monitoring-api"
  application                   = "hmpps-electronic-monitoring-api"
  github_team                   = "hmpps-electronic-monitoring"
  environment                   = var.environment # Should match environment name used in helm values file e.g. values-dev.yaml
  selected_branch_patterns      = ["main"]
  is_production                 = var.is_production
  application_insights_instance = "dev"
  source_template_repo          = "hmpps-template-kotlin"
  github_token                  = var.github_token
  namespace                     = var.namespace
  kubernetes_cluster            = var.kubernetes_cluster
  # ECR is already provisioned by module "ecr" in ecr.tf
  enable_ecr = false
}
