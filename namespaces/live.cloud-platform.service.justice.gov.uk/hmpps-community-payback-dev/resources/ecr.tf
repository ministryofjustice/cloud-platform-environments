/*
 * Make sure that you use the latest version of the module by changing the
 * `ref=` value in the `source` attribute to the latest version listed on the
 * releases page of this repository.
 *
 */

# Container repository for the Community Payback maintenance page image, built by
# https://github.com/ministryofjustice/hmpps-community-payback-maintenance and
# deployed to all hmpps-community-payback-* namespaces.
module "maintenance_page_ecr" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-ecr-credentials?ref=8.0.2"

  # Repository configuration
  repo_name = "hmpps-community-payback-maintenance"

  # OpenID Connect configuration
  oidc_providers      = ["github"]
  github_repositories = ["hmpps-community-payback-maintenance"]

  # Tags
  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name # also used for naming the container repository
  namespace              = var.namespace # also used for creating a Kubernetes ConfigMap
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
}
