# IRSA configuration for the Reference Data API.
# Creates a Kubernetes service account linked to an AWS IAM role,
# allowing the application to authenticate securely with AWS.

module "irsa" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-irsa?ref=2.1.0"

  # EKS cluster configuration
  eks_cluster_name = var.eks_cluster_name

  # Service account used by the Reference Data API
  service_account_name = "hmpps-reference-data-api-irsa"

  # IAM policies will be added when AWS resource access is required,
  # such as publishing domain events to SNS or consuming messages from SQS.
  role_policy_arns = {}

  # Standard Cloud Platform resource tags
  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  namespace              = var.namespace
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
}