resource "random_password" "arcadedb_password" {
  length  = 32
  special = false
}

resource "random_password" "arcadedb_cluster_token" {
  length  = 32
  special = false
}

resource "random_password" "clickhouse_password" {
  length  = 32
  special = false
}

resource "random_password" "pages_session_secret" {
  length  = 32
  special = false
}

resource "kubernetes_secret" "app_secrets" {
  metadata {
    name      = "pna-poc-secrets"
    namespace = var.namespace
  }

  data = {
    # Read by the ArcadeDB and ClickHouse pods
    ARCADEDB_PASSWORD      = random_password.arcadedb_password.result
    ARCADEDB_CLUSTER_TOKEN = random_password.arcadedb_cluster_token.result
    CLICKHOUSE_PASSWORD    = random_password.clickhouse_password.result

    ARCADEDB_ROOT_PASSWORD = random_password.arcadedb_password.result
    CLICKHOUSE_PASSWORD    = random_password.clickhouse_password.result
    PAGES_SESSION_SECRET   = random_password.pages_session_secret.result
  }
}