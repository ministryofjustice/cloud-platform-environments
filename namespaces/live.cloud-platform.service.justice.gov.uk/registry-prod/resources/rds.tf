module "rds_instance" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-rds-instance?ref=9.2.0"

  vpc_name = var.vpc_name

  db_engine                = "postgres"
  db_engine_version        = "17.11"
  rds_family               = "postgres17"
  db_instance_class        = "db.t4g.small"
  db_max_allocated_storage = "20"

  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  namespace              = var.namespace
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
}

resource "kubernetes_secret" "rds" {
  metadata {
    name      = "artifactory-database"
    namespace = var.namespace
  }

  data = {
    url                   = "jdbc:postgresql://${module.rds_instance.rds_instance_endpoint}/${module.rds_instance.database_name}?sslmode=require"
    user                  = module.rds_instance.database_username
    password              = module.rds_instance.database_password
    rds_instance_endpoint = module.rds_instance.rds_instance_endpoint
    rds_instance_address  = module.rds_instance.rds_instance_address
    database_name         = module.rds_instance.database_name
    database_username     = module.rds_instance.database_username
    database_password     = module.rds_instance.database_password
  }
}
