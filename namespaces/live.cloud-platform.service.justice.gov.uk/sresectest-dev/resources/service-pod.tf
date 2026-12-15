module "service_pod" {
   source = "github.com/ministryofjustice/cloud-platform-terraform-service-pod?ref=1.3.0" # use the latest release


  # Configuration
  namespace            = var.namespace
  service_account_name = module.irsa.service_account.name # see irsa.tf for an example of irsa
}