data "aws_caller_identity" "current" {}

locals {
  bedrock_model_id          = "anthropic.claude-haiku-4-5-20251001-v1:0"
  bedrock_inference_profile = "eu.${local.bedrock_model_id}"
}

module "irsa" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-irsa?ref=2.1.0"

  eks_cluster_name     = var.eks_cluster_name
  namespace            = var.namespace
  service_account_name = "laurium-ui"

  role_policy_arns = {
    bedrock = aws_iam_policy.bedrock.arn
  }

  application            = var.application
  business_unit          = var.business_unit
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
  is_production          = var.is_production
  team_name              = var.team_name
}

data "aws_iam_policy_document" "bedrock" {
  statement {
    sid     = "InvokeLauriumModel"
    actions = ["bedrock:InvokeModel"]

    resources = [
      # EU cross-region inference profile in this account
      "arn:aws:bedrock:eu-west-2:${data.aws_caller_identity.current.account_id}:inference-profile/${local.bedrock_inference_profile}",
      # Underlying model in whichever EU region the profile routes to
      "arn:aws:bedrock:*::foundation-model/${local.bedrock_model_id}",
    ]
  }
}

resource "aws_iam_policy" "bedrock" {
  name   = "${var.namespace}-bedrock"
  policy = data.aws_iam_policy_document.bedrock.json
}
