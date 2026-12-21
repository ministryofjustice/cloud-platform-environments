module "serviceaccount" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-serviceaccount?ref=1.2.1"

  namespace          = var.namespace
  kubernetes_cluster = var.kubernetes_cluster

  github_repositories = [var.repo_name]

  # Creates the KUBE_UAT_* secrets in this GitHub environment instead of at
  # repository level, so only jobs approved for the environment can read them.
  github_environments = ["review-uat"]

  github_actions_secret_kube_cert      = var.github_actions_secret_kube_cert
  github_actions_secret_kube_token     = var.github_actions_secret_kube_token
  github_actions_secret_kube_cluster   = var.github_actions_secret_kube_cluster
  github_actions_secret_kube_namespace = var.github_actions_secret_kube_namespace

  # Namespace-scoped permissions needed to manage per-PR Helm releases
  # (app, postgres subchart, ingress) and the shared ClamAV deployment.
  serviceaccount_rules = [
    {
      api_groups = [""]
      resources = [
        "pods",
        "services",
        "configmaps",
        "secrets",
        "serviceaccounts",
        "persistentvolumeclaims",
      ]
      verbs = [
        "get",
        "list",
        "watch",
        "create",
        "update",
        "patch",
        "delete",
      ]
    },
    {
      api_groups = [
        "apps",
        "batch",
        "networking.k8s.io",
        "policy",
      ]
      resources = [
        "deployments",
        "replicasets",
        "statefulsets",
        "jobs",
        "cronjobs",
        "ingresses",
        "networkpolicies",
        "poddisruptionbudgets",
      ]
      verbs = [
        "get",
        "list",
        "watch",
        "create",
        "update",
        "patch",
        "delete",
      ]
    },
  ]
  serviceaccount_token_rotated_date = "07-12-2026"
}
