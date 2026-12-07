
module "sp_rds" {
  source                 = "github.com/ministryofjustice/cloud-platform-terraform-rds-instance?ref=9.2.0"
  vpc_name               = var.vpc_name
  team_name              = var.team_name
  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  environment_name       = var.environment_name
  infrastructure_support = var.infrastructure_support
  namespace              = var.namespace

  snapshot_identifier = "arn:aws:rds:eu-west-2:754256621582:snapshot:sentence-planning-prod-post-migration"      # Full ARN of the snapshot to restore from, e.g. arn:aws:rds:eu-west-2:<account-id>:snapshot:<snapshot name>
  is_migration        = true      # Copy the snapshot and encrypt it with this module's KMS key
  db_name             = null      # Inherit the database name from the snapshot

  # If the rds_name is not specified a random name will be generated ( cp-* )
  # Changing the RDS name requires the RDS to be re-created (destroy + create)
  rds_name = "sp-prod"

  # enable performance insights
  performance_insights_enabled = true

  # change the postgres version as you see fit.
  db_engine_version = "16"

  # change the instance class as you see fit.
  db_instance_class = "db.t4g.small"

  # rds_family should be one of: postgres10, postgres11, postgres12, postgres13, postgres14
  # Pick the one that defines the postgres version the best
  rds_family = "postgres16"

  # Some engines can't apply some parameters without a reboot(ex postgres9.x cant apply force_ssl immediate).
  # You will need to specify "pending-reboot" here, as default is set to "immediate".
  # db_parameter = [
  #   {
  #     name         = "rds.force_ssl"
  #     value        = "0"
  #     apply_method = "pending-reboot"
  #   }
  # ]

  # use "allow_major_version_upgrade" when upgrading the major version of an engine
  allow_major_version_upgrade = "true"

  # Enable auto start and stop of the RDS instances during 10:00 PM - 6:00 AM for cost saving, recommended for non-prod instances
  enable_rds_auto_start_stop = false

  # This will rotate the db password. Update the value to the current date.
  db_password_rotated_date = "07-12-2026"

  enable_irsa = true
}

resource "kubernetes_secret" "sp_rds" {
  metadata {
    name      = "sp-rds-postgresql-instance-output"
    namespace = var.namespace
  }

  data = {
    rds_instance_endpoint = module.sp_rds.rds_instance_endpoint
    database_name         = module.sp_rds.database_name
    database_username     = module.sp_rds.database_username
    database_password     = module.sp_rds.database_password
    rds_instance_address  = module.sp_rds.rds_instance_address
  }
}
