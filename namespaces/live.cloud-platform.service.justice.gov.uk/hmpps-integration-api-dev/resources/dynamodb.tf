module "dynamodb-legacy-events" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-dynamodb-cluster?ref=4.1.0"

  team_name              = var.team_name
  application            = var.application
  business_unit          = var.business_unit
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
  is_production          = var.is_production
  namespace              = var.namespace
  hash_key               = "pk"
  ttl_attribute          = "ttl"

  attributes = [
    {
      name = "pk"
      type = "S"
    },
    {
      name = "prison_id"
      type = "S"
    },
    {
      name = "last_updated"
      type = "S"
    }
  ]

  global_secondary_indexes = [
    {
      name            = "offender_event_prison_id_index"
      hash_key        = "prison_id"
      range_key        = "prison_id"
      non_key_attributes = ["pk","last_updated"]
      projection_type = "INCLUDE"
      read_capacity   = 5
      write_capacity  = 5
    },
    {
      name            = "offender_event_last_updated_index"
      hash_key        = "prison_id"
      range_key       = "last_updated"
      non_key_attributes = ["pk"]
      projection_type = "INCLUDE"
      read_capacity   = 5
      write_capacity  = 5
    }
  ]
}

resource "kubernetes_secret" "dynamodb_legacy_event_output" {
  metadata {
    name      = "dynamodb-legacy-event-output"
    namespace = var.namespace
  }

  data = {
    table_name = module.dynamodb-legacy-events.table_name
    table_arn  = module.dynamodb-legacy-events.table_arn
  }
}


data "aws_iam_policy_document" "legacy_event_db_access" {
  statement {
    actions   = [
      "dynamodb:GetItem",
      "dynamodb:PutItem",
      "dynamodb:UpdateItem",
      "dynamodb:Scan",
      "dynamodb:Query",
      "dynamodb:DeleteItem",
    ]
    resources = [module.dynamodb-legacy-events.table_arn]
  }
}

resource "aws_iam_policy" "legacy_event_db_policy" {
  name        = "${var.namespace}_legacy_event_db_policy"
  description = "Grants R/W access to specified DynamoDB table"
  policy      = data.aws_iam_policy_document.legacy_event_db_access.json
}
