module "hmpps_probation_account_admin_ui" {
  source                        = "github.com/ministryofjustice/cloud-platform-terraform-hmpps-template?ref=1.3.0"
  github_repo                   = "hmpps-probation-account-admin-ui"
  application                   = "hmpps-probation-account-admin-ui"
  github_team                   = "hmpps-people-on-probation-platform-devs"
  environment                   = var.environment
  reviewer_teams                = ["hmpps-people-on-probation-platform-devs", "hmpps-people-on-probation-platform-live"]
  selected_branch_patterns      = ["main", "release/*", "feature/*"]
  is_production                 = var.is_production
  application_insights_instance = "preprod"
  source_template_repo          = "hmpps-template-typescript"
  github_token                  = var.github_token
  namespace                     = var.namespace
  kubernetes_cluster            = var.kubernetes_cluster
  enable_ecr                    = true
}

module "hmpps_probation_account_admin_ui_elasticache_redis" {
  source                 = "github.com/ministryofjustice/cloud-platform-terraform-elasticache-cluster?ref=8.2.0"
  vpc_name               = var.vpc_name
  team_name              = var.team_name
  business_unit          = var.business_unit
  application            = module.hmpps_probation_account_admin_ui.application
  is_production          = var.is_production
  namespace              = var.namespace
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support

  preferred_cache_cluster_azs = ["eu-west-2a", "eu-west-2c"]

  node_type            = "cache.t4g.small"
  engine_version       = "7.0"
  parameter_group_name = "default.redis7"

  providers = {
    aws = aws.london
  }
}

resource "kubernetes_secret" "hmpps_probation_account_admin_ui_elasticache_redis" {
  metadata {
    name      = "${module.hmpps_probation_account_admin_ui.application}-elasticache-redis"
    namespace = var.namespace
  }

  data = {
    primary_endpoint_address = module.hmpps_probation_account_admin_ui_elasticache_redis.primary_endpoint_address
    auth_token               = module.hmpps_probation_account_admin_ui_elasticache_redis.auth_token
    member_clusters          = jsonencode(module.hmpps_probation_account_admin_ui_elasticache_redis.member_clusters)
    replication_group_id     = module.hmpps_probation_account_admin_ui_elasticache_redis.replication_group_id
  }
}
