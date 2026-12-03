module "serviceaccount" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-serviceaccount?ref=1.2.1"

  namespace          = var.namespace
  kubernetes_cluster = var.kubernetes_cluster

  serviceaccount_token_rotated_date = "01-01-2000"

  # GitHub Actions secrets (KUBE_CERT, KUBE_TOKEN) are created in these repos for CI/CD.
  github_repositories = ["justice-data-quality-platform"]
  # Scope the secrets to the "prod" GitHub environment so each env has its own KUBE_* values.
  github_environments = ["prod"]
}
