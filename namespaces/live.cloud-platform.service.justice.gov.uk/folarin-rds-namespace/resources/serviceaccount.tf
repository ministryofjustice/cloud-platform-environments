module "serviceaccount" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-serviceaccount?ref=1.2.1"

  namespace          = var.namespace
  kubernetes_cluster = var.kubernetes_cluster

  serviceaccount_token_rotated_date = "17-12-2026"

  # Creates GitHub Actions secrets containing the ca.crt and token for the deploy pipeline
  github_repositories = ["cloud-platform-ip-tracing-test-app"]

  # Module defaults, plus HTTPRoutes so the pipeline can deploy the Envoy Gateway route
  serviceaccount_rules = [
    {
      api_groups = [""]
      resources  = ["pods/portforward", "deployment", "secrets", "services", "configmaps", "pods"]
      verbs      = ["patch", "get", "create", "update", "delete", "list", "watch"]
    },
    {
      api_groups = ["extensions", "apps", "batch", "networking.k8s.io", "policy"]
      resources  = ["deployments", "ingresses", "cronjobs", "jobs", "replicasets", "poddisruptionbudgets", "networkpolicies"]
      verbs      = ["get", "update", "delete", "create", "patch", "list", "watch"]
    },
    {
      api_groups = ["monitoring.coreos.com"]
      resources  = ["prometheusrules", "servicemonitors"]
      verbs      = ["*"]
    },
    {
      api_groups = ["autoscaling"]
      resources  = ["hpa", "horizontalpodautoscalers"]
      verbs      = ["get", "update", "delete", "create", "patch", "list", "watch"]
    },
    {
      api_groups = ["gateway.networking.k8s.io"]
      resources  = ["httproutes"]
      verbs      = ["get", "update", "delete", "create", "patch", "list", "watch"]
    },
  ]
}
