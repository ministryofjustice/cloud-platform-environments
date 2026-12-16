resource "kubernetes_manifest" "artifactory_secret" {
  manifest = {
    "apiVersion" = "external-secrets.io/v1"
    "kind"       = "ExternalSecret"
    "metadata" = {
      "namespace" = var.namespace
      "name"      = "artifactory-keys"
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
        "name" = "artifactory-keys"
      }
      "dataFrom" = [
        {
          "extract" = {
            "key" = "registry/artifactory-keys"
          }
        }
      ]
    }
  }
}
