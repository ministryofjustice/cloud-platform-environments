module "cap_dynamodb" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-dynamodb-cluster?ref=4.1.0"

  team_name              = var.team_name
  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
  namespace              = var.namespace

  hash_key       = "planId"
  hash_key_type  = "S"

  range_key      = "pdfId"
  range_key_type = "S"
}

resource "kubernetes_secret" "cap_dynamodb" {
  metadata {
    name      = "cap-dynamodb-output"
    namespace = var.namespace
  }

  data = {
    table_name = module.cap_dynamodb.table_name
    table_arn  = module.cap_dynamodb.table_arn
  }
}

module "cap_dynamodb_arrangements" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-dynamodb-cluster?ref=4.1.0"

  team_name              = var.team_name
  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
  namespace              = var.namespace

  hash_key       = "arrangementId"
  hash_key_type  = "S"

  range_key      = "arrangement"
  range_key_type = "S"
}

resource "kubernetes_secret" "cap_dynamodb_arrangements" {
  metadata {
    name      = "cap-dynamodb-arrangements-output"
    namespace = var.namespace
  }

  data = {
    table_name = module.cap_dynamodb_arrangements.table_name
    table_arn  = module.cap_dynamodb_arrangements.table_arn
  }
}

module "cap_dynamodb_plans" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-dynamodb-cluster?ref=4.1.0"

  team_name              = var.team_name
  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
  namespace              = var.namespace

  hash_key       = "arrangementId"
  hash_key_type  = "S"

  range_key      = "planId"
  range_key_type = "S"
}

resource "kubernetes_secret" "cap_dynamodb_plans" {
  metadata {
    name      = "cap-dynamodb-plans-output"
    namespace = var.namespace
  }

  data = {
    table_name = module.cap_dynamodb_plans.table_name
    table_arn  = module.cap_dynamodb_plans.table_arn
  }
}