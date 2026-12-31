# AWS CLI maintenance pod using the existing S3-enabled service account.
module "service_pod" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-service-pod?ref=1.3.0"

  namespace            = var.namespace
  service_account_name = module.irsa.service_account.name
}
