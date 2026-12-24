locals {
  # Modernisation Platform (DPR) account that hosts the Datahub secret for this environment
  mp_account_id = "771283872747"

  dpr_db_secret = {
    username           = postgresql_role.digital_prison_reporting.name
    user               = postgresql_role.digital_prison_reporting.name
    password           = random_password.dpr_password.result
    endpoint           = module.rds.rds_instance_address
    heartbeat_endpoint = module.rds.rds_instance_address # no read replica in dev, so the primary is used for both
    port               = "5432"
    db_name            = module.rds.database_name
  }
}

provider "postgresql" {
  database         = module.rds.database_name
  host             = module.rds.rds_instance_address
  port             = 5432
  username         = module.rds.database_username
  password         = module.rds.database_password
  expected_version = "16"
  sslmode          = "require"
  superuser        = false
}

resource "random_password" "dpr_password" {
  length  = 32
  special = false

  keepers = {
    last_changed = "2026-12-07"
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

resource "postgresql_grant_role" "digital_prison_reporting_rds_superuser" {
  role       = postgresql_role.digital_prison_reporting.name
  grant_role = "rds_superuser"
}

resource "postgresql_grant_role" "digital_prison_reporting_rds_replication" {
  role       = postgresql_role.digital_prison_reporting.name
  grant_role = "rds_replication"
}

resource "kubernetes_secret_v1" "dpr_db_credentials" {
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
