resource "kubernetes_manifest" "artifactory_secret" {
  for_each = toset(["artifactory-keys", "artifactory-database"])

  manifest = {
    "apiVersion" = "external-secrets.io/v1"
    "kind"       = "ExternalSecret"
    "metadata" = {
      "namespace" = var.namespace
      "name"      = each.key
      "labels" = {
        "managed/by" : "terraform"
      }
    }
    "spec" = {
      "refreshInterval" = "5m"
      "secretStoreRef" = {
        "kind" = "SecretStore"
        "name" = kubernetes_manifest.developer_experience_secret_store.manifest["metadata"]["name"]
      }
      "target" = {
        "name" = each.key
      }
      "dataFrom" = [
        {
          "extract" = {
            "key" = "registry/${each.key}"
          }
        }
      ]
    }
  }
}
