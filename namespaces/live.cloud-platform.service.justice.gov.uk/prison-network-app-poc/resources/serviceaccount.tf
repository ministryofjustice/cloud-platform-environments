module "serviceaccount" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-serviceaccount?ref=1.2.1"

  namespace = var.namespace
  kubernetes_cluster = var.kubernetes_cluster

  serviceaccount_token_rotated_date = "01-01-2000"

  # Uncomment and provide repository names to create github actions secrets
  # containing the ca.crt and token for use in github actions CI/CD pipelines
  github_repositories = ["prison-networking-app-poc"]

  # Permissions for our deploy pipeline: the moudle's default list, plus persistentvolumeclaims
  # and statefulsets, for the app's databases
  serviceaccount_rules = [
    {
      api_groups = [""]
      resources = [
        "pods/portforward",
        "deployment",
        "secrets",
        "services",
        "configmaps",
        "pods",
        "persistentvolumeclaims", # added: the app's storage volumes
      ]
      verbs = ["patch", "get", "create", "update", "delete", "list", "watch"]
    },
    {
      api_groups = ["extensions", "apps", "batch", "networking.k8s.io", "policy"]
      resources = [
        "deployments",
        "ingresses",
        "cronjobs",
        "jobs",
        "replicasets",
        "poddisruptionbudgets",
        "networkpolicies",
        "statefulsets", # added: ArcadeDB and ClickHouse
      ]
      verbs = ["get", "update", "delete", "create", "patch", "list", "watch"]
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
  ]
}
