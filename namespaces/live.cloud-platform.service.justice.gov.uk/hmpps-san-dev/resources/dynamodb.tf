module "hmpps_san_info" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-dynamodb-cluster?ref=4.1.0"

  team_name              = var.team_name
  application            = "san-health-ping-info"
  business_unit          = var.business_unit
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
  is_production          = var.is_production
  namespace              = var.namespace

  hash_key       = "service_environment"
  hash_key_type  = "S"
  range_key      = "recorded_at_epoch"
  range_key_type = "N"

  enable_encryption            = "true"
  enable_autoscaler            = "false"
  autoscale_min_read_capacity  = null
  autoscale_min_write_capacity = null
  ttl_attribute                = "Expires"
  billing_mode                 = "PAY_PER_REQUEST"

  providers = {
    aws = aws.london
  }
}

module "hmpps_san_health" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-dynamodb-cluster?ref=4.1.0"

  team_name              = var.team_name
  application            = "san-health-ping-health"
  business_unit          = var.business_unit
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
  is_production          = var.is_production
  namespace              = var.namespace

  hash_key       = "service_environment"
  hash_key_type  = "S"
  range_key      = "recorded_at_epoch"
  range_key_type = "N"

  enable_encryption            = "true"
  enable_autoscaler            = "false"
  autoscale_min_read_capacity  = null
  autoscale_min_write_capacity = null
  ttl_attribute                = "Expires"
  billing_mode                 = "PAY_PER_REQUEST"

  providers = {
    aws = aws.london
  }
}

module "hmpps_san_version" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-dynamodb-cluster?ref=4.1.0"

  team_name              = var.team_name
  application            = "san-health-ping-version"
  business_unit          = var.business_unit
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
  is_production          = var.is_production
  namespace              = var.namespace

  hash_key       = "service_environment"
  hash_key_type  = "S"
  range_key      = "recorded_at_epoch"
  range_key_type = "N"

  enable_encryption            = "true"
  enable_autoscaler            = "false"
  autoscale_min_read_capacity  = null
  autoscale_min_write_capacity = null
  ttl_attribute                = "Expires"
  billing_mode                 = "PAY_PER_REQUEST"

  providers = {
    aws = aws.london
  }
}

data "aws_iam_policy_document" "hmpps_san_dynamodb_iam_policy_doc" {
  statement {
    actions = [
      "dynamodb:BatchGetItem",
      "dynamodb:BatchWriteItem",
      "dynamodb:ConditionCheckItem",
      "dynamodb:DeleteItem",
      "dynamodb:GetItem",
      "dynamodb:PutItem",
      "dynamodb:Query",
      "dynamodb:Scan",
      "dynamodb:TransactGetItems",
      "dynamodb:TransactWriteItems",
      "dynamodb:UpdateItem",
      "dynamodb:DescribeTable"
    ]

    resources = [
      module.hmpps_san_info.table_arn,
      "${module.hmpps_san_info.table_arn}/index/*",
      module.hmpps_san_health.table_arn,
      "${module.hmpps_san_health.table_arn}/index/*",
      module.hmpps_san_version.table_arn,
      "${module.hmpps_san_version.table_arn}/index/*",
    ]
  }
}

resource "aws_iam_policy" "hmpps_san_dynamodb_policy" {
  name        = "${var.namespace}-san-dynamodb-access"
  description = "Access policy for DynamoDB tables"
  policy      = data.aws_iam_policy_document.hmpps_san_dynamodb_iam_policy_doc.json
}

resource "kubernetes_secret" "san_dynamodb" {
  metadata {
    name      = "hmpps-san-dynamodb"
    namespace = var.namespace
  }

  data = {
    info_table_name    = module.hmpps_san_info.table_name
    info_table_arn     = module.hmpps_san_info.table_arn
    health_table_name  = module.hmpps_san_health.table_name
    health_table_arn   = module.hmpps_san_health.table_arn
    version_table_name = module.hmpps_san_version.table_name
    version_table_arn  = module.hmpps_san_version.table_arn
  }
}

module "hmpps_san_shared_dynamodb_irsa" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-irsa?ref=2.1.0"

  eks_cluster_name     = var.eks_cluster_name
  namespace            = var.namespace
  service_account_name = "san-dynamodb"

  role_policy_arns = {
    hmpps_san_dynamodb_dml = aws_iam_policy.hmpps_san_dynamodb_policy.arn
  }

  business_unit          = var.business_unit
  application            = "san-health-ping"
  is_production          = var.is_production
  team_name              = var.team_name
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
}

