data "aws_sqs_queue" "hmpps_audit" {
  provider = aws.london
  name     = "Digital-Prison-Services-dev-hmpps_audit_queue"
}

data "aws_iam_policy_document" "hmpps_audit_publish" {
  statement {
    actions   = ["sqs:SendMessage"]
    resources = [data.aws_sqs_queue.hmpps_audit.arn]
  }
}

resource "aws_iam_policy" "hmpps_audit_publish" {
  provider = aws.london
  name     = "${var.namespace}-audit-publish"
  policy   = data.aws_iam_policy_document.hmpps_audit_publish.json
}

module "ui_irsa" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-irsa?ref=2.1.0"

  eks_cluster_name     = var.eks_cluster_name
  namespace            = var.namespace
  service_account_name = "hmpps-activities-management"
  role_policy_arns = {
    audit_queue_publish = aws_iam_policy.hmpps_audit_publish.arn
  }

  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
}
