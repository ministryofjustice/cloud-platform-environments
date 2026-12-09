module "editor-rds-instance" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-rds-instance?ref=9.2.0"

  vpc_name                   = var.vpc_name
  db_backup_retention_period = var.db_backup_retention_period
  application                = "formbuilder-editor"
  environment_name           = var.environment_name
  is_production              = var.is_production
  namespace                  = var.namespace
  infrastructure_support     = var.infrastructure_support
  team_name                  = var.team_name
  business_unit              = "Platforms"
  prepare_for_major_upgrade  = false
  db_engine_version          = var.db_engine_version
  rds_family                 = "postgres15"
  db_instance_class          = var.db_instance_class
  enable_irsa                = true

  providers = {
    aws = aws.london
  }

  snapshot_identifier = "cloud-platform-39a50b9fc8f3c40b-formbuilder-saas-test-drexercise-09122026"
  deletion_protection = false
}

resource "kubernetes_secret" "editor-rds-instance" {
  metadata {
    name      = "rds-instance-formbuilder-editor-${var.environment_name}"
    namespace = "formbuilder-saas-${var.environment_name}"
  }

  data = {
    # postgres://USER:PASSWORD@HOST:PORT/NAME
    url = "postgres://${module.editor-rds-instance.database_username}:${module.editor-rds-instance.database_password}@${module.editor-rds-instance.rds_instance_endpoint}/${module.editor-rds-instance.database_name}"
  }
}
