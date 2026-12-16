module "testserviceaccount" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-serviceaccount?ref=1.2.1"

  namespace = var.namespace
  kubernetes_cluster = var.kubernetes_cluster
  serviceaccount_name = var.serviceaccount_name_e2e_tests

  role_name = "${var.serviceaccount_name_e2e_tests}-role"
  rolebinding_name = "${var.serviceaccount_name_e2e_tests}-rolebinding"
  github_actions_secret_kube_cert     = "KUBE_CERT_${var.serviceaccount_suffix}"
  github_actions_secret_kube_token    = "KUBE_TOKEN_${var.serviceaccount_suffix}"
  github_actions_secret_kube_cluster  = "KUBE_CLUSTER_${var.serviceaccount_suffix}"
  github_actions_secret_kube_namespace = "KUBE_NAMESPACE_${var.serviceaccount_suffix}"

  github_repositories = ["laa-ai-document-parser-poc-verification"]
  github_environments = ["dev"]
}
