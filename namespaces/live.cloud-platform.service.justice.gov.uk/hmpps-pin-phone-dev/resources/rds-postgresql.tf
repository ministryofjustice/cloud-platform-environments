# Retrieve mp_dps_sg_name SG group ID, CP-MP-INGRESS
data "aws_security_group" "mp_dps_sg" {
  name = var.mp_dps_sg_name
}

module "rds" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-rds-instance?ref=9.2.0"

  # VPC configuration
  vpc_name = var.vpc_name
  
  vpc_security_group_ids = [
    data.aws_security_group.mp_dps_sg.id
  ]

  # RDS configuration
  allow_minor_version_upgrade  = true
  allow_major_version_upgrade  = false
  performance_insights_enabled = false
  db_max_allocated_storage     = "500"

  # PostgreSQL specifics
  db_engine         = "postgres"
  db_engine_version = "17.11"
  rds_family        = "postgres17"
  db_instance_class = "db.t4g.micro"

  # Tags
  application            = var.application
  business_unit          = var.business_unit
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
  is_production          = var.is_production
  namespace              = var.namespace
  team_name              = var.team_name

  # Configure Parameter Groups
  db_parameter = [
    {
      name         = "rds.logical_replication"
      value        = "1"
      apply_method = "pending-reboot"
    },
    {
      name         = "shared_preload_libraries"
      value        = "pglogical"
      apply_method = "pending-reboot"
    },
    {
      name         = "max_wal_size"
      value        = "1024"
      apply_method = "immediate"
    },
    {
      name         = "wal_sender_timeout"
      value        = "0"
      apply_method = "immediate"
    },
    {
      name         = "max_slot_wal_keep_size"
      value        = "40000"
      apply_method = "immediate"
    }
  ]

  # If you want to assign AWS permissions to a k8s pod in your namespace - ie service pod for CLI queries,
  # uncomment below:

  # enable_irsa = true

  # If you want to enable Cloudwatch logging for this postgres RDS instance, uncomment the code below:
  # opt_in_xsiam_logging = true
}

# To create a read replica, use the below code and update the values to specify the RDS instance
# from which you are replicating. In this example, we're assuming that rds is the
# source RDS instance and read-replica is the replica we are creating.

resource "kubernetes_secret" "rds" {
  metadata {
    name      = "rds-postgresql-instance-output"
    namespace = var.namespace
  }

  data = {
    rds_instance_endpoint = module.rds.rds_instance_endpoint
    database_name         = module.rds.database_name
    database_username     = module.rds.database_username
    database_password     = module.rds.database_password
    rds_instance_address  = module.rds.rds_instance_address
  }
  /* You can replace all of the above with the following, if you prefer to
     * use a single database URL value in your application code:
     *
     * url = "postgres://${module.rds.database_username}:${module.rds.database_password}@${module.rds.rds_instance_endpoint}/${module.rds.database_name}"
     *
     */
}

# Configmap to store non-sensitive data related to the RDS instance

resource "kubernetes_config_map" "rds" {
  metadata {
    name      = "rds-postgresql-instance-output"
    namespace = var.namespace
  }

  data = {
    database_name = module.rds.database_name
    db_identifier = module.rds.db_identifier
  }
}

locals {
  dpr_db_secret = {
    username           = postgresql_role.digital_prison_reporting.name
    user               = postgresql_role.digital_prison_reporting.name
    password           = random_password.dpr_password.result
    endpoint           = module.rds.rds_instance_address
    heartbeat_endpoint = "" # should be blank, unless we later add a read replica
    port               = module.rds.rds_instance_port
    db_name            = module.rds.database_name
  }

  dpr_secret_pin = "arn:aws:secretsmanager:eu-west-2:771283872747:secret:external/dpr-dps-pin-phone-source-secrets-5EnoQK"
}

resource "kubernetes_secret_v1" "db_credentials" {
  metadata {
    name      = "dpr-db-credentials"
    namespace = var.namespace
  }

  type = "Opaque"

  data = {
    for key, value in local.dpr_db_secret :
    key => tostring(value)
  }
}

# Provider settings for creating the role.
provider "postgresql" {
  database         = module.rds.database_name
  host             = module.rds.rds_instance_address
  port             = module.rds.rds_instance_port
  username         = module.rds.database_username
  password         = module.rds.database_password
  expected_version = "17.11"
  sslmode          = "require"
  superuser        = false
}

# DPR User Data
resource "random_password" "dpr_password" {
  length  = 16
  special = false

  keepers = {
    last_changed = "2026-12-01"
  }
}

resource "postgresql_role" "digital_prison_reporting" {
  name     = "digital_prison_reporting"
  login    = true
  password = random_password.dpr_password.result

  lifecycle {
    ignore_changes = [roles]
  }
}

resource "postgresql_grant_role" "digital_prison_reporting_rds_replication" {
  role       = postgresql_role.digital_prison_reporting.name
  grant_role = "rds_replication"
}

resource "aws_secretsmanager_secret_version" "db" {
  #provider  = aws.secrets
  secret_id = local.dpr_secret_pin

  secret_string = jsonencode(local.dpr_db_secret)
}

resource "postgresql_grant" "dpr_schema_usage" {
  database    = module.rds.database_name
  role        = postgresql_role.digital_prison_reporting.name
  schema      = "public"
  object_type = "schema"
  privileges  = ["USAGE"]
}

resource "postgresql_grant" "dpr_table_select" {
  database    = module.rds.database_name
  role        = postgresql_role.digital_prison_reporting.name
  schema      = "public"
  object_type = "table"
  privileges  = ["SELECT"]
}

resource "postgresql_default_privileges" "dpr_future_tables" {
  database    = module.rds.database_name
  role        = postgresql_role.digital_prison_reporting.name
  owner       = module.rds.database_username
  schema      = "public"
  object_type = "table"
  privileges  = ["SELECT"]
}

resource "aws_secretsmanager_secret_version" "db" {
  provider  = aws.secrets   # uses the assumed intermediary role
  secret_id = local.dpr_secret_pin
  secret_string = jsonencode(local.dpr_db_secret)
}
