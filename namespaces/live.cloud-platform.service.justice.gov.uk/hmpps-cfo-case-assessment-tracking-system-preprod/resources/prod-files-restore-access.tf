# Supports a manual prod -> preprod files refresh, where an operator lists
# prod's files bucket and copies the objects into preprod's bucket from the
# service pod (e.g. with `aws s3 sync`).
#
# Prod and preprod share an AWS account, so this identity policy is
# sufficient; no change to the prod bucket policy is needed.
locals {
  prod_files_bucket_name = "hmpps-cfo-case-assessment-tracking-system-bucket-production"
  prod_files_bucket_arn  = "arn:aws:s3:::${local.prod_files_bucket_name}"
  prod_files_bucket_host = "${local.prod_files_bucket_name}.s3.eu-west-2.amazonaws.com" # allowed through Envoy in egress-controls.tf
}

# Allows preprod's IRSA-bound service account to list and read objects in
# prod's files bucket, so they can be copied into preprod. This is
# intentionally read-only (no Put/Delete/Abort) - preprod must never be able to
# write to prod's bucket. s3:GetObjectTagging is required because
# `aws s3 sync` copies object tags.
resource "aws_iam_policy" "read_prod_files_bucket" {
  name        = "${var.namespace}-read-prod-files-bucket"
  description = "Allows listing and reading objects in prod's files bucket so they can be copied into preprod"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "s3:ListBucket",
          "s3:GetBucketLocation"
        ],
        Resource = local.prod_files_bucket_arn
      },
      {
        Effect = "Allow",
        Action = [
          "s3:GetObject",
          "s3:GetObjectTagging"
        ],
        Resource = "${local.prod_files_bucket_arn}/*"
      }
    ]
  })
}
