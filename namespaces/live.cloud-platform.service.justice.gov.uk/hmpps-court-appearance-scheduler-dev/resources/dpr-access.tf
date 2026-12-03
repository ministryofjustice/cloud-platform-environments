data "aws_security_group" "mp_dps_sg" {
  name = var.mp_dps_sg_name
}

data "aws_vpc" "selected" {
  filter {
    name   = "tag:Name"
    values = [var.vpc_name == "live" ? "live-1" : var.vpc_name]
  }
}

resource "aws_security_group" "data_factory_rds" {
  name        = "data-factory-mp-cp-sg"
  description = "Allow data-factory-moj-dev connectivity to RDS"
  vpc_id      = data.aws_vpc.selected.id

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_security_group_rule" "data_factory_ingress" {
  type              = "ingress"
  protocol          = "tcp"
  from_port         = 5432
  to_port           = 5432
  cidr_blocks       = ["10.26.16.0/21"]
  security_group_id = aws_security_group.data_factory_rds.id
}

resource "aws_security_group_rule" "data_factory_egress" {
  type              = "egress"
  protocol          = "tcp"
  from_port         = 5432
  to_port           = 5432
  cidr_blocks       = ["10.26.16.0/21"]
  security_group_id = aws_security_group.data_factory_rds.id
}

module "secrets_kms" {
  source  = "terraform-aws-modules/kms/aws"
  version = "2.2.1"

  aliases                 = ["${var.namespace}-secrets"]
  description             = "KMS key for ${var.application} secrets"
  deletion_window_in_days = 7

  key_statements = [
    {
      sid = "AllowModernisationPlatformDecrypt"
      actions = [
        "kms:Decrypt",
        "kms:DescribeKey"
      ]
      principals = [
        {
          type        = "AWS"
          identifiers = ["arn:aws:iam::110695445580:role/service-role/DMSSecretManagerAccessRole-court-appearance-scheduler-devdms-con", "arn:aws:iam::110695445580:role/court-appearance-scheduler-dev-sg-connectivity-test"]
        }
      ]
      resources = ["*"]
    }
  ]
}

module "secret_ingestion_dms" {
  source  = "terraform-aws-modules/secrets-manager/aws"
  version = "1.3.0"

  name        = "${var.namespace}-ingestion-dms"
  description = "Shared secret/token used by the MP Data Hub ingestion pipeline for DMS."
  kms_key_id  = module.secrets_kms.key_id

  ignore_secret_changes = true
  secret_string         = "populate-manually"

  create_policy = true

  policy_statements = {
    AllowCrossAccountAccess = {
      sid    = "AllowCrossAccountAccess"
      effect = "Allow"

      principals = [
        {
          type        = "AWS"
          identifiers = ["arn:aws:iam::110695445580:role/service-role/DMSSecretManagerAccessRole-court-appearance-scheduler-devdms-con"]
        }
      ]

      actions   = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"]
      resources = ["*"]
    }
  }
}

module "secret_ingestion_lambda_metadata" {
  source  = "terraform-aws-modules/secrets-manager/aws"
  version = "1.3.0"

  name        = "${var.namespace}-ingestion-lambda-metadata"
  description = "Shared secret/token used by the MP Data Hub ingestion pipeline for lambda metadata generator."
  kms_key_id  = module.secrets_kms.key_id

  ignore_secret_changes = true
  secret_string         = "populate-manually"

  create_policy = true

  policy_statements = {
    AllowCrossAccountAccess = {
      sid    = "AllowCrossAccountAccess"
      effect = "Allow"

      principals = [
        {
          type        = "AWS"
          identifiers = ["arn:aws:iam::110695445580:role/court-appearance-scheduler-dev-sg-connectivity-test"]
        }
      ]

      actions   = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"]
      resources = ["*"]
    }
  }
}