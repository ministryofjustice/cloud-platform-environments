/*
 * S3 bucket for Hale Platform (WordPress) media uploads.
 *
 * Keep `ref=` up to date with the latest release of the module:
 * https://github.com/ministryofjustice/cloud-platform-terraform-s3-bucket/releases
 */
module "s3_bucket" {
  source                 = "github.com/ministryofjustice/cloud-platform-terraform-s3-bucket?ref=5.3.1"
  team_name              = var.team_name
  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
  namespace              = var.namespace

  # Keep previous versions of objects so overwritten or deleted media can be recovered.
  versioning = true

  # Expire old versions after 180 days. Current objects are never expired.
  lifecycle_rule = [
    {
      enabled                                = true
      id                                     = "expire-noncurrent-versions-180d"
      abort_incomplete_multipart_upload_days = 7

      noncurrent_version_expiration = [
        {
          days = 180
        },
      ]

      expiration = [
        {
          expired_object_delete_marker = true
        },
      ]
    },
  ]

  # Public access is blocked; media is served via CloudFront.
  acl                           = "private"
  enable_allow_block_pub_access = true

  /*
   * For other options (logging, cors_rule, bucket_policy, user_policy), see:
   * https://github.com/ministryofjustice/cloud-platform-terraform-s3-bucket#inputs
   */

  providers = {
    aws = aws.london
  }
}

resource "kubernetes_secret" "s3_bucket" {
  metadata {
    name      = "s3-bucket-output"
    namespace = var.namespace
  }

  data = {
    bucket_arn  = module.s3_bucket.bucket_arn
    bucket_name = module.s3_bucket.bucket_name
  }
}
