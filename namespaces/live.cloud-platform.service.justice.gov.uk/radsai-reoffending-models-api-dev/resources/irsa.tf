data "aws_iam_policy_document" "export_objects_read" {
  statement {
    actions   = ["s3:GetObject"]
    resources = ["arn:aws:s3:::mojap-radsai-reoffending-models-api-export/*"]
  }
}

resource "aws_iam_policy" "export_objects_read" {
  name   = "radsai-reoffending-models-api-export-objects-read"
  policy = data.aws_iam_policy_document.export_objects_read.json
}

module "irsa" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-irsa?ref=2.1.0"

  eks_cluster_name     = var.eks_cluster_name
  service_account_name = "${var.team_name}-${var.environment}"
  namespace            = var.namespace

  role_policy_arns = {
    export_objects_read = aws_iam_policy.export_objects_read.arn
  }

  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
}
