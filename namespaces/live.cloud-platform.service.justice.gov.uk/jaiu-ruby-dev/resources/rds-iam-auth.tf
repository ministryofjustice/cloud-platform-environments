/*
 * IAM database authentication for the RDS instance in rds-postgresql.tf.
 *
 * The ruby-backend pods (irsa.tf) log in as the database user below with a
 * short-lived IAM token instead of the master password. The user itself is
 * created inside PostgreSQL (CREATE ROLE ... LOGIN; GRANT rds_iam TO ...) by
 * the application's setup job, which still uses the master password.
 */
locals {
  rds_iam_database_username = "ruby_backend"
}

data "aws_caller_identity" "current" {}

resource "aws_iam_policy" "rds_iam_connect" {
  name        = "${var.namespace}-rds-iam-connect"
  path        = "/cloud-platform/"
  description = "Allow rds-db:connect as ${local.rds_iam_database_username} on the ${var.namespace} RDS instance"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "rds-db:connect"
        Resource = "arn:aws:rds-db:eu-west-2:${data.aws_caller_identity.current.account_id}:dbuser:${module.rds.resource_id}/${local.rds_iam_database_username}"
      }
    ]
  })

  tags = {
    business-unit          = var.business_unit
    application            = var.application
    is-production          = var.is_production
    owner                  = var.team_name
    environment-name       = var.environment
    infrastructure-support = var.infrastructure_support
    namespace              = var.namespace
  }
}
