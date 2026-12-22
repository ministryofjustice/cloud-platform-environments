module "irsa" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-irsa?ref=2.1.0"

  # EKS configuration
  eks_cluster_name = var.eks_cluster_name

  # IRSA configuration
  service_account_name = "hale-platform-dev-service"
  namespace            = var.namespace # this is also used as a tag

  # Attach the appropriate policies using a key => value map
  # If you're using Cloud Platform provided modules (e.g. SNS, S3), these
  # provide an output called `irsa_policy_arn` that can be used.
  role_policy_arns = {
    s3                     = module.s3_bucket.irsa_policy_arn,
    s3_cross_bucket_policy = aws_iam_policy.s3_cross_bucket_policy.arn,
    ecr                    = module.ecr_credentials.irsa_policy_arn,
    ecr2                   = module.ecr_feed_parser.irsa_policy_arn
    rds                    = module.rds.irsa_policy_arn
    cloudfront             = aws_iam_policy.cloudfront_access_policy.arn
    s3_version_protection  = aws_iam_policy.s3_version_protection.arn
  }

  # Tags
  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
}

data "aws_iam_policy_document" "s3_cross_bucket_policy" {
  # Provide list of permissions and target AWS account resources to allow access to
  statement {
    actions = [
      "s3:ListBucket",
    ]
    resources = [
      "arn:aws:s3:::cloud-platform-e218f50a4812967ba1215eaecede923f", # prod
      "arn:aws:s3:::cloud-platform-62f8d0a2889981191680c9ad82b1f8cf", # staging
      "arn:aws:s3:::cloud-platform-f90b68639e12a88881c27434d72d6119", # demo
      "arn:aws:s3:::lawcom-prod-storage-11jsxou24uy7q",               #tacticalproducts legacy account
      "arn:aws:s3:::justicejobs-prod-storage-u1mo8w50uvqm",           #tacticalproducts legacy account
      "arn:aws:s3:::sifocc-prod-storage-7f6qtyoj7wir",                #tacticalproducts legacy account
      "arn:aws:s3:::npm-prod-storage-19n0nag2nk8xk",                  #tacticalproducts legacy account
      "arn:aws:s3:::layobservers-prod-storage-nu2yj19yczbd"           #tacticalproducts legacy account
    ]
  }
  statement {
    actions = [
      "s3:ListBucket",
      "s3:GetObject",
      "s3:PutObject",
      "s3:GetObjectAcl",
      "s3:PutObjectAcl",
      "s3:GetObjectTagging"
    ]
    resources = [
      "arn:aws:s3:::cloud-platform-e218f50a4812967ba1215eaecede923f/*", # prod
      "arn:aws:s3:::cloud-platform-62f8d0a2889981191680c9ad82b1f8cf/*", # staging
      "arn:aws:s3:::cloud-platform-f90b68639e12a88881c27434d72d6119/*", # demo
      "arn:aws:s3:::lawcom-prod-storage-11jsxou24uy7q/*",               #tacticalproducts legacy account
      "arn:aws:s3:::justicejobs-prod-storage-u1mo8w50uvqm/*",           #tacticalproducts legacy account
      "arn:aws:s3:::sifocc-prod-storage-7f6qtyoj7wir/*",                #tacticalproducts legacy account
      "arn:aws:s3:::npm-prod-storage-19n0nag2nk8xk/*",                  #tacticalproducts legacy account
      "arn:aws:s3:::layobservers-prod-storage-nu2yj19yczbd/*"           #tacticalproducts legacy account
    ]
  }
}

resource "aws_iam_policy" "s3_cross_bucket_policy" {
  name   = "hale-platform-dev-s3-cross-bucket-policy"
  policy = data.aws_iam_policy_document.s3_cross_bucket_policy.json

  tags = {
    business_unit          = var.business_unit
    application            = var.application
    is_production          = var.is_production
    team_name              = var.team_name
    environment_name       = var.environment
    infrastructure_support = var.infrastructure_support
  }
}

data "aws_iam_policy_document" "cloudfront_access_policy" {
  statement {
    effect = "Allow"
    actions = [
      "cloudfront:GetDistribution",
      "cloudfront:ListDistributions",
      "cloudfront:CreateInvalidation",
      "cloudfront:GetInvalidation",
      "cloudfront:ListInvalidations",
      "cloudfront:GetCachePolicy"
    ]
    resources = [
      "*"
    ]
  }
}


resource "aws_iam_policy" "cloudfront_access_policy" {
  name   = "hale-platform-dev-cloudfront-access-policy"
  policy = data.aws_iam_policy_document.cloudfront_access_policy.json


  tags = {
    business_unit          = var.business_unit
    application            = var.application
    is_production          = var.is_production
    team_name              = var.team_name
    environment_name       = var.environment
    infrastructure_support = var.infrastructure_support
  }
}

# Protects the bucket's object versions. The S3 module's IRSA policy allows
# s3:DeleteObjectVersion; the explicit Deny overrides it so this service account
# can't permanently delete versions (only the bucket's lifecycle rule removes
# them). Also allows reading the versioning and lifecycle settings, so tools
# such as WORM can check versioning is on before restoring old versions.
data "aws_iam_policy_document" "s3_version_protection" {
  statement {
    sid    = "DenyPermanentDeletionOfObjectVersions"
    effect = "Deny"
    actions = [
      "s3:DeleteObjectVersion"
    ]
    resources = [
      "${module.s3_bucket.bucket_arn}/*"
    ]
  }

  statement {
    sid    = "ReadVersioningAndLifecycle"
    effect = "Allow"
    actions = [
      "s3:GetBucketVersioning",
      "s3:GetLifecycleConfiguration"
    ]
    resources = [
      module.s3_bucket.bucket_arn
    ]
  }
}

resource "aws_iam_policy" "s3_version_protection" {
  name   = "hale-platform-dev-s3-version-protection-policy"
  policy = data.aws_iam_policy_document.s3_version_protection.json

  tags = {
    business_unit          = var.business_unit
    application            = var.application
    is_production          = var.is_production
    team_name              = var.team_name
    environment_name       = var.environment
    infrastructure_support = var.infrastructure_support
  }
}
