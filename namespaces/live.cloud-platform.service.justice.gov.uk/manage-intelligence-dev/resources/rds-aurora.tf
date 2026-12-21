module "rds_aurora" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-rds-aurora?ref=4.3.0"

  # VPC configuration
  vpc_name = var.vpc_name

  # Database configuration
  engine         = "aurora-postgresql"
  engine_version = "17.11"
  engine_mode    = "provisioned"
  instance_type  = "db.serverless"
  serverlessv2_scaling_configuration = {
    min_capacity = 1
    max_capacity = 4
  }
  replica_count                = 1
  performance_insights_enabled = true
  allow_major_version_upgrade  = true
  db_parameter_group_name      = resource.aws_db_parameter_group.default.name

  # Tags
  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  namespace              = var.namespace
  environment_name       = var.environment-name
  infrastructure_support = var.infrastructure_support

  providers = {
    aws = aws.london
  }
}

resource "aws_db_parameter_group" "default" {
  name   = module.rds_aurora.db_cluster_identifier
  family = "aurora-postgresql17"

  lifecycle {
    create_before_destroy = true
  }

  parameter {
    name  = "log_error_verbosity"
    value = "TERSE"
  }
}


resource "random_id" "manage_intelligence_update_role_password" {
  byte_length = 32
}

resource "random_id" "manage_intelligence_read_role_password" {
  byte_length = 32
}

resource "kubernetes_secret" "manage_intelligence_rds_aurora" {
  metadata {
    name      = "manage-intelligence-rds-aurora-instance-output"
    namespace = var.namespace
  }

  data = {
    rds_cluster_endpoint                = module.rds_aurora.rds_cluster_endpoint
    rds_cluster_reader_endpoint         = module.rds_aurora.rds_cluster_reader_endpoint
    db_cluster_identifier               = module.rds_aurora.db_cluster_identifier
    database_name                       = module.rds_aurora.database_name
    database_username                   = module.rds_aurora.database_username
    database_password                   = module.rds_aurora.database_password
    manage_intelligence_update_password = random_id.manage_intelligence_update_role_password.b64_url
    manage_intelligence_read_password   = random_id.manage_intelligence_read_role_password.b64_url
    url                                 = "postgres://${module.rds_aurora.database_username}:${module.rds_aurora.database_password}@${module.rds_aurora.rds_cluster_endpoint}/${module.rds_aurora.database_name}"
    reader_url                          = "postgres://${module.rds_aurora.database_username}:${module.rds_aurora.database_password}@${module.rds_aurora.rds_cluster_reader_endpoint}/${module.rds_aurora.database_name}"
  }
}

# DB connection details and role passwords for hmpps-ims-ai-api service.
# Master credentials are deliberately not included.

resource "random_password" "ims_ai_flyway_password" {
  length  = 32
  special = false

  keepers = {
    last_changed = "2026-12-16"
  }
}

resource "random_password" "ims_ai_app_password" {
  length  = 32
  special = false

  keepers = {
    last_changed = "2026-12-16"
  }
}

resource "random_password" "ims_ai_app_readonly_password" {
  length  = 32
  special = false

  keepers = {
    last_changed = "2026-12-16"
  }
}

resource "kubernetes_secret" "hmpps_ims_ai_api_db" {
  metadata {
    name      = "hmpps-ims-ai-api-db"
    namespace = var.namespace
  }

  data = {
    db_cluster_identifier       = module.rds_aurora.db_cluster_identifier
    rds_cluster_endpoint        = module.rds_aurora.rds_cluster_endpoint
    rds_cluster_reader_endpoint = module.rds_aurora.rds_cluster_reader_endpoint
    database_name               = module.rds_aurora.database_name
    flyway_user_password        = random_password.ims_ai_flyway_password.result
    app_user_password           = random_password.ims_ai_app_password.result
    app_readonly_user_password  = random_password.ims_ai_app_readonly_password.result
  }
}
