data "kubernetes_secret" "common" {
  metadata {
    name      = "common"
    namespace = "hmpps-probation-integration-services-${var.environment_name}"
  }
}

resource "kubernetes_secret" "common" {
  metadata {
    name      = "common"
    namespace = var.namespace
  }
  data = data.kubernetes_secret.common.data
}

data "kubernetes_secret" "export_bucket" {
  metadata {
    name      = "export-bucket"
    namespace = "hmpps-tier-${var.environment_name}"
  }
}

resource "kubernetes_secret" "export_bucket" {
  metadata {
    name      = "export-bucket"
    namespace = var.namespace
  }
  data = data.kubernetes_secret.export_bucket.data
}
