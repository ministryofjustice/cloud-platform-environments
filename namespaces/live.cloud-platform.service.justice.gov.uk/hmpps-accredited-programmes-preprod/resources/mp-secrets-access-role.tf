# Intermediary CP IAM role used by Terraform to write the Datahub (DPR) database
# credentials into a secret in the Modernisation Platform account.
# Only the manager-concourse user can assume it.

resource "aws_iam_role" "mp_secrets_access" {
  name        = "accredited-programmes-${var.environment}-mp-secrets-access"
  description = "Intermediary role for Terraform to write the DPR secret in the Modernisation Platform"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowConcourseToAssume"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::754256621582:user/cloud-platform/manager-concourse"
        }
        Action = "sts:AssumeRole"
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

resource "aws_iam_policy" "mp_secrets_write" {
  name        = "accredited-programmes-${var.environment}-mp-secrets-write"
  description = "Allows updating the DPR cross-account secret in the Modernisation Platform"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ReadAndUpdateMPSecret"
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret",
          "secretsmanager:PutSecretValue",
          "secretsmanager:UpdateSecret"
        ]
        Resource = [
          "arn:aws:secretsmanager:eu-west-2:${local.mp_account_id}:secret:external/dpr-pr-accredited-programmes-source-secrets-*"
        ]
      },
      {
        Sid    = "UseMPKMSKeyForSecret"
        Effect = "Allow"
        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:DescribeKey",
          "kms:GenerateDataKey"
        ]
        Resource = "arn:aws:kms:eu-west-2:${local.mp_account_id}:key/*"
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

resource "aws_iam_role_policy_attachment" "mp_secrets_write" {
  role       = aws_iam_role.mp_secrets_access.name
  policy_arn = aws_iam_policy.mp_secrets_write.arn
}
