resource "aws_iam_policy" "frontend_s3_deploy" {
  name        = "${var.namespace}-frontend-s3-deploy"
  description = "Allow CI to sync static assets to the ${var.namespace} frontend S3 bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ListFrontendBucket"
        Effect = "Allow"
        Action = [
          "s3:ListBucket",
          "s3:GetBucketLocation",
        ]
        Resource = aws_s3_bucket.frontend.arn
      },
      {
        Sid    = "ManageFrontendObjects"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
        ]
        Resource = "${aws_s3_bucket.frontend.arn}/*"
      },
    ]
  })
}

resource "aws_iam_policy" "frontend_cloudfront_invalidate" {
  name        = "${var.namespace}-frontend-cloudfront-invalidate"
  description = "Allow CI to invalidate the ${var.namespace} CloudFront distribution after deploy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "InvalidateFrontendDistribution"
        Effect = "Allow"
        Action = [
          "cloudfront:GetDistribution",
          "cloudfront:ListDistributions",
          "cloudfront:CreateInvalidation",
          "cloudfront:GetInvalidation",
          "cloudfront:ListInvalidations",
        ]
        Resource = aws_cloudfront_distribution.frontend.arn
      },
    ]
  })
}

resource "aws_iam_policy" "transactions_audit_dynamodb" {
  name        = "${var.namespace}-transactions-audit-dynamodb"
  description = "Allow read/write access to the ${var.namespace} transactions audit DynamoDB table and its indexes"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ManageTransactionsAuditTable"
        Effect = "Allow"
        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:UpdateItem",
          "dynamodb:DeleteItem",
          "dynamodb:Query",
          "dynamodb:Scan",
          "dynamodb:BatchGetItem",
          "dynamodb:BatchWriteItem",
          "dynamodb:DescribeTable",
        ]
        Resource = [
          aws_dynamodb_table.transactions_audit.arn,
          "${aws_dynamodb_table.transactions_audit.arn}/index/*",
        ]
      },
      {
        Sid    = "UseTransactionsAuditTableKey"
        Effect = "Allow"
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey",
          "kms:DescribeKey",
        ]
        Resource = aws_kms_alias.rds.target_key_arn
      },
    ]
  })
}

resource "aws_iam_policy" "bps_metadata_dynamodb" {
  name        = "${var.namespace}-bps-metadata-dynamodb"
  description = "Allow read/write access to the ${var.namespace} BPS metadata DynamoDB table and its indexes"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ManageBpsMetadataTable"
        Effect = "Allow"
        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:UpdateItem",
          "dynamodb:DeleteItem",
          "dynamodb:Query",
          "dynamodb:Scan",
          "dynamodb:BatchGetItem",
          "dynamodb:BatchWriteItem",
          "dynamodb:DescribeTable",
        ]
        Resource = [
          aws_dynamodb_table.bps_metadata.arn,
          "${aws_dynamodb_table.bps_metadata.arn}/index/*",
        ]
      },
      {
        Sid    = "UseBpsMetadataTableKey"
        Effect = "Allow"
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey",
          "kms:DescribeKey",
        ]
        Resource = aws_kms_alias.rds.target_key_arn
      },
    ]
  })
}

resource "aws_iam_policy" "bps_irsa_metadata_dynamodb" {
  name        = "${var.namespace}-bps-irsa-metadata-dynamodb"
  description = "Allow BPS to read and write its payment job metadata"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ReadAndWriteBpsMetadata"
        Effect = "Allow"
        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:UpdateItem",
          "dynamodb:Scan",
          "dynamodb:Query",
          "dynamodb:TransactWriteItems",
          "dynamodb:ConditionCheckItem"
        ]
        Resource = [
          aws_dynamodb_table.bps_metadata.arn,
          "${aws_dynamodb_table.bps_metadata.arn}/index/*",
        ]
      },
    ]
  })
}

resource "aws_iam_policy" "bps_irsa_transactions_audit" {
  name        = "${var.namespace}-bps-irsa-transactions-audit"
  description = "Allow BPS to write transaction audit records"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "WriteTransactionsAudit"
        Effect = "Allow"
        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:TransactWriteItems",
          "dynamodb:Scan",
          "dynamodb:Query",
          "dynamodb:UpdateItem",
          "dynamodb:ConditionCheckItem"
        ]
        Resource = [
          aws_dynamodb_table.transactions_audit.arn,
          "${aws_dynamodb_table.transactions_audit.arn}/index/*"
        ]
      },
    ]
  })
}

resource "aws_iam_policy" "bps_irsa_password_encryption_kms" {
  name        = "${var.namespace}-bps-irsa-password-encryption-kms"
  description = "Allow BPS to encrypt payment-file passwords and use the DynamoDB encryption key"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "UseBpsEncryptionKey"
        Effect = "Allow"
        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:GenerateDataKey",
          "kms:DescribeKey",
        ]
        Resource = aws_kms_alias.rds.target_key_arn
      },
    ]
  })
}

resource "aws_iam_policy" "bps_irsa_payment_reconciliation_sqs" {
  name        = "${var.namespace}-bps-irsa-payment-reconciliation-sqs"
  description = "Allow BPS to consume payment reconciliation messages"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ConsumeReconciliationMessages"
        Effect = "Allow"
        Action = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:ChangeMessageVisibility",
          "sqs:GetQueueAttributes",
        ]
        Resource = module.bps_payment_reconciliation_queue.sqs_arn
      },
      {
        Sid      = "ReadReconciliationFiles"
        Effect   = "Allow"
        Action   = "s3:GetObject"
        Resource = "${data.aws_s3_bucket.bps_reconciliation.arn}/reconciliation*"
      },
      {
        Sid      = "DecryptReconciliationMessages"
        Effect   = "Allow"
        Action   = "kms:Decrypt"
        Resource = data.aws_kms_alias.bps_payment_reconciliation_queue.target_key_arn
        Condition = {
          StringEquals = {
            "kms:ViaService" = "sqs.eu-west-2.amazonaws.com"
          }
        }
      },
      {
        Sid      = "UsePaymentPasswordKey"
        Effect   = "Allow"
        Action   = ["kms:Encrypt", "kms:Decrypt"]
        Resource = aws_kms_key.bps_payment_password.arn
        Condition = {
          StringEquals = {
            "kms:EncryptionContext:purpose" = "civil-payment-file-password"
          }
        }
      },
    ]
  })
}

# -----------------------------------------------------------------------------
# GitHub OIDC Role
#
# Allows GitHub Actions to assume an IAM role via OIDC to deploy the frontend application.
#
# Modified from the terraform-aws-modules/iam/aws//modules/iam-github-oidc-role module to allow for more flexible
# configuration of the trust policy, as the module does not currently support the `job_workflow_ref` condition
# key which is used to restrict access to specific workflow(s) on specific branch(es)
#
# References:
# https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-with-reusable-workflows
# https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_iam-condition-keys.html#condition-keys-wif
# https://registry.terraform.io/modules/terraform-aws-modules/iam/aws/5.9.2/submodules/iam-github-oidc-role
# -----------------------------------------------------------------------------
data "aws_partition" "current" {}
data "aws_caller_identity" "current" {}

locals {
  # Just extra safety incase someone passes in a url with `https://`
  provider_url = replace(var.oidc_role_provider_url, "https://", "")
  account_id   = data.aws_caller_identity.current.account_id
  partition    = data.aws_partition.current.partition
}

data "aws_iam_policy_document" "github_oidc_policy" {
  statement {
    sid    = "GithubOidcAuth"
    effect = "Allow"
    actions = [
      "sts:TagSession",
      "sts:AssumeRoleWithWebIdentity"
    ]

    principals {
      type        = "Federated"
      identifiers = ["arn:${local.partition}:iam::${local.account_id}:oidc-provider/${local.provider_url}"]
    }

    condition {
      test     = "ForAllValues:StringEquals"
      variable = "${local.provider_url}:iss"
      values   = ["https://${local.provider_url}"]
    }

    condition {
      test     = "ForAllValues:StringEquals"
      variable = "${local.provider_url}:aud"
      values   = [var.oidc_role_audience]
    }

    condition {
      test     = "StringLike"
      variable = "${local.provider_url}:sub"
      values   = ["repo:ministryofjustice/${var.github_repository}:environment:${var.environment}"]
    }

    condition {
      test     = "StringLike"
      variable = "${local.provider_url}:job_workflow_ref"
      values   = ["ministryofjustice/${var.github_repository}/${var.oidc_role_workflow_file}@refs/heads/${var.oidc_role_workflow_branch}"]
    }

    condition {
      test     = "StringLike"
      variable = "${local.provider_url}:job_workflow_ref"
      values   = ["ministryofjustice/${var.github_repository}/${var.oidc_role_frontend_deploy_workflow_file}@refs/heads/*"]
    }
  }
}

resource "aws_iam_role" "github_oidc_iam_role" {
  name_prefix = "${var.namespace}-github-oidc"
  path        = var.oidc_role_path

  assume_role_policy    = data.aws_iam_policy_document.github_oidc_policy.json
  force_detach_policies = var.oidc_role_force_detach_policies
}

resource "aws_iam_role_policy_attachment" "github_oidc_policy_attach_s3" {
  role       = aws_iam_role.github_oidc_iam_role.name
  policy_arn = aws_iam_policy.frontend_s3_deploy.arn
}

resource "aws_iam_role_policy_attachment" "github_oidc_policy_attach_cloudfront" {
  role       = aws_iam_role.github_oidc_iam_role.name
  policy_arn = aws_iam_policy.frontend_cloudfront_invalidate.arn
}

resource "kubernetes_secret" "github_oidc_iam_role" {
  metadata {
    name      = "github-oidc-iam-role"
    namespace = var.namespace
  }

  data = {
    role_arn = aws_iam_role.github_oidc_iam_role.arn
  }
}