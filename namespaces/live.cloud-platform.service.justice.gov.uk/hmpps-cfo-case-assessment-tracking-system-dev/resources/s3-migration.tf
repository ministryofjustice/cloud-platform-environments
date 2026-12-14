# Temporary read access to the existing dev S3 buckets (in a separate AWS
# account) so files can be copied into the buckets in this namespace from the
# service pod (service_pod.tf) using `aws s3 sync`.
#
# The source buckets must also have a bucket policy, in the source account,
# allowing this namespace's IRSA role (module.irsa.role_arn) to read them.
# Remove this file and its entry in irsa.tf once the migration is verified.
locals {
  # TODO: replace placeholders with the real source bucket names
  migration_source_buckets = [
    "<SOURCE-REGULAR-BUCKET-NAME>",
    "<SOURCE-BACKUP-BUCKET-NAME>",
  ]

  # TODO: replace placeholder with the source buckets' region (e.g. eu-west-1)
  migration_source_region = "<SOURCE-REGION>"

  # Hostnames the AWS CLI uses to reach the source buckets; allowed through
  # Envoy in egress-controls.tf.
  migration_source_hosts = [for b in local.migration_source_buckets : "${b}.s3.${local.migration_source_region}.amazonaws.com"]
}

data "aws_iam_policy_document" "s3_migrate_source" {
  statement {
    sid       = "ListSourceBuckets"
    actions   = ["s3:ListBucket", "s3:GetBucketLocation"]
    resources = [for b in local.migration_source_buckets : "arn:aws:s3:::${b}"]
  }

  statement {
    sid = "ReadSourceObjects"
    actions = [
      "s3:GetObject",
      "s3:GetObjectVersion",
      "s3:GetObjectTagging",
    ]
    resources = [for b in local.migration_source_buckets : "arn:aws:s3:::${b}/*"]
  }
}

resource "aws_iam_policy" "s3_migrate_source" {
  name_prefix = "cfo-cats-s3-migrate-source-${var.environment}-"
  policy      = data.aws_iam_policy_document.s3_migrate_source.json
}

# Exposes the IRSA role ARN so it can be read with `cloud-platform decode-secret`
# and used in the source bucket policies.
resource "kubernetes_secret" "s3_migration_irsa" {
  metadata {
    name      = "s3-migration-irsa-output"
    namespace = var.namespace
  }

  data = {
    rolearn = module.irsa.role_arn
  }
}
