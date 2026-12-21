module "serviceaccount" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-serviceaccount?ref=1.2.1"

  namespace                         = var.namespace
  kubernetes_cluster                = var.kubernetes_cluster
  serviceaccount_name               = "terraform-deployer"
  serviceaccount_token_rotated_date = "15-12-2026"

  serviceaccount_rules = [
    {
      api_groups = [""]
      resources  = ["configmaps", "secrets", "serviceaccounts", "services"]
      verbs      = ["create", "delete", "get", "list", "patch", "update", "watch"]
    },
    {
      api_groups = [""]
      resources  = ["pods", "persistentvolumeclaims"]
      verbs      = ["get", "list", "watch"]
    },
    {
      api_groups = ["apps"]
      resources  = ["statefulsets"]
      verbs      = ["create", "delete", "get", "list", "patch", "update", "watch"]
    },
    {
      api_groups = ["networking.k8s.io"]
      resources  = ["ingresses", "networkpolicies"]
      verbs      = ["create", "delete", "get", "list", "patch", "update", "watch"]
    },
    {
      api_groups = ["policy"]
      resources  = ["poddisruptionbudgets"]
      verbs      = ["create", "delete", "get", "list", "patch", "update", "watch"]
    },
  ]
}

resource "kubernetes_service_account_v1" "eso" {
  metadata {
    namespace = var.namespace
    name      = "registry-eso"
    annotations = {
      "eks.amazonaws.com/role-arn" = "arn:aws:iam::031879841473:role/registry-cloud-platform-eso"
    }
  }
}
