module "ecr_entry" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-ecr-credentials?ref=8.0.2"

  repo_name = "${var.namespace}-entry-ecr"

  oidc_providers        = ["github"]
  github_repositories   = ["SOCEntry"]
  deletion_protection   = false
  github_actions_prefix = "TEMP_PROD"

  lifecycle_policy = local.ecr_lifecycle_policy

  # Tags
  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  namespace              = var.namespace
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
}

resource "kubernetes_secret" "ecr_entry" {
  metadata {
    name      = "ecr-repo-${var.namespace}-entry"
    namespace = var.namespace
  }

  data = {
    repo_arn = module.ecr_entry.repo_arn
    repo_url = module.ecr_entry.repo_url
  }
}
