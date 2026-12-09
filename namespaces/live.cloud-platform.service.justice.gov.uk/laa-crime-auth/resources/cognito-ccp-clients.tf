# ORCHESTRATION SERVICE
resource "aws_cognito_user_pool_client" "orchestration_client_ccp_dev" {
  name                                 = var.cognito_user_pool_orchestration_client_name_dev
  user_pool_id                         = aws_cognito_user_pool.ccp_user_pool.id
  explicit_auth_flows                  = ["ALLOW_REFRESH_TOKEN_AUTH"]
  allowed_oauth_flows                  = ["client_credentials"]
  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_scopes                 = aws_cognito_resource_server.ccp_resource_server.scope_identifiers
  prevent_user_existence_errors        = "ENABLED"
  supported_identity_providers         = ["COGNITO"]
  generate_secret                      = true
}

resource "aws_cognito_user_pool_client" "orchestration_client_ccp_tst" {
  name                                 = var.cognito_user_pool_orchestration_client_name_tst
  user_pool_id                         = aws_cognito_user_pool.ccp_user_pool.id
  explicit_auth_flows                  = ["ALLOW_REFRESH_TOKEN_AUTH"]
  allowed_oauth_flows                  = ["client_credentials"]
  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_scopes                 = aws_cognito_resource_server.ccp_resource_server.scope_identifiers
  prevent_user_existence_errors        = "ENABLED"
  supported_identity_providers         = ["COGNITO"]
  generate_secret                      = true
}

resource "aws_cognito_user_pool_client" "orchestration_client_ccp_uat" {
  name                                 = var.cognito_user_pool_orchestration_client_name_uat
  user_pool_id                         = aws_cognito_user_pool.ccp_user_pool.id
  explicit_auth_flows                  = ["ALLOW_REFRESH_TOKEN_AUTH"]
  allowed_oauth_flows                  = ["client_credentials"]
  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_scopes                 = aws_cognito_resource_server.ccp_resource_server.scope_identifiers
  prevent_user_existence_errors        = "ENABLED"
  supported_identity_providers         = ["COGNITO"]
  generate_secret                      = true
}

resource "aws_cognito_user_pool_client" "orchestration_client_ccp_prd" {
  name                                 = var.cognito_user_pool_orchestration_client_name_prd
  user_pool_id                         = aws_cognito_user_pool.ccp_user_pool.id
  explicit_auth_flows                  = ["ALLOW_REFRESH_TOKEN_AUTH"]
  allowed_oauth_flows                  = ["client_credentials"]
  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_scopes                 = aws_cognito_resource_server.ccp_resource_server.scope_identifiers
  prevent_user_existence_errors        = "ENABLED"
  supported_identity_providers         = ["COGNITO"]
  generate_secret                      = true
}

# K8S SECRET
resource "kubernetes_secret" "aws_cognito_user_pool_ccp_dev" {
  metadata {
    name      = "ccp-dev-client-credentials"
    namespace = var.namespace
  }
  data = {
    orchestration_client_id = aws_cognito_user_pool_client.orchestration_client_ccp_dev.id
    orchestration_client_secret = aws_cognito_user_pool_client.orchestration_client_ccp_dev.client_secret
  }
}

resource "kubernetes_secret" "aws_cognito_user_pool_ccp_tst" {
  metadata {
    name      = "ccp-tst-client-credentials"
    namespace = var.namespace
  }
  data = {
    orchestration_client_id = aws_cognito_user_pool_client.orchestration_client_ccp_tst.id
    orchestration_client_secret = aws_cognito_user_pool_client.orchestration_client_ccp_tst.client_secret
  }
}

resource "kubernetes_secret" "aws_cognito_user_pool_ccp_uat" {
  metadata {
    name      = "ccp-uat-client-credentials"
    namespace = var.namespace
  }
  data = {
    orchestration_client_id = aws_cognito_user_pool_client.orchestration_client_ccp_uat.id
    orchestration_client_secret = aws_cognito_user_pool_client.orchestration_client_ccp_uat.client_secret
  }
}

resource "kubernetes_secret" "aws_cognito_user_pool_ccp_prd" {
  metadata {
    name      = "ccp-prd-client-credentials"
    namespace = var.namespace
  }
  data = {
    orchestration_client_id = aws_cognito_user_pool_client.orchestration_client_ccp_prd.id
    orchestration_client_secret = aws_cognito_user_pool_client.orchestration_client_ccp_prd.client_secret
  }
}

# Functional Tests

resource "aws_cognito_user_pool_client" "functional_tests_client_ccp_dev" {
  name                                 = var.cognito_user_pool_functional_tests_name_dev
  user_pool_id                         = aws_cognito_user_pool.ccp_user_pool.id
  explicit_auth_flows                  = ["ALLOW_REFRESH_TOKEN_AUTH"]
  allowed_oauth_flows                  = ["client_credentials"]
  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_scopes                 = aws_cognito_resource_server.ccp_resource_server.scope_identifiers
  prevent_user_existence_errors        = "ENABLED"
  supported_identity_providers         = ["COGNITO"]
  generate_secret                      = true
}

# Replacement for functional_tests_client_ccp_dev (credentials rotation, LASB-5184).
# Delete the original client once the functional tests are using this one.
resource "aws_cognito_user_pool_client" "functional_tests_client_ccp_dev_v2" {
  name                                 = var.cognito_user_pool_functional_tests_name_dev_v2
  user_pool_id                         = aws_cognito_user_pool.ccp_user_pool.id
  explicit_auth_flows                  = ["ALLOW_REFRESH_TOKEN_AUTH"]
  allowed_oauth_flows                  = ["client_credentials"]
  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_scopes                 = aws_cognito_resource_server.ccp_resource_server.scope_identifiers
  prevent_user_existence_errors        = "ENABLED"
  supported_identity_providers         = ["COGNITO"]
  generate_secret                      = true
}

resource "aws_cognito_user_pool_client" "functional_tests_client_ccp_tst" {
  name                                 = var.cognito_user_pool_functional_tests_name_tst
  user_pool_id                         = aws_cognito_user_pool.ccp_user_pool.id
  explicit_auth_flows                  = ["ALLOW_REFRESH_TOKEN_AUTH"]
  allowed_oauth_flows                  = ["client_credentials"]
  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_scopes                 = aws_cognito_resource_server.ccp_resource_server.scope_identifiers
  prevent_user_existence_errors        = "ENABLED"
  supported_identity_providers         = ["COGNITO"]
  generate_secret                      = true
}

# Replacement for functional_tests_client_ccp_tst (credentials rotation, LASB-5184).
# Delete the original client once the functional tests are using this one.
resource "aws_cognito_user_pool_client" "functional_tests_client_ccp_tst_v2" {
  name                                 = var.cognito_user_pool_functional_tests_name_tst_v2
  user_pool_id                         = aws_cognito_user_pool.ccp_user_pool.id
  explicit_auth_flows                  = ["ALLOW_REFRESH_TOKEN_AUTH"]
  allowed_oauth_flows                  = ["client_credentials"]
  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_scopes                 = aws_cognito_resource_server.ccp_resource_server.scope_identifiers
  prevent_user_existence_errors        = "ENABLED"
  supported_identity_providers         = ["COGNITO"]
  generate_secret                      = true
}

resource "aws_cognito_user_pool_client" "functional_tests_client_ccp_uat" {
  name                                 = var.cognito_user_pool_functional_tests_name_uat
  user_pool_id                         = aws_cognito_user_pool.ccp_user_pool.id
  explicit_auth_flows                  = ["ALLOW_REFRESH_TOKEN_AUTH"]
  allowed_oauth_flows                  = ["client_credentials"]
  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_scopes                 = aws_cognito_resource_server.ccp_resource_server.scope_identifiers
  prevent_user_existence_errors        = "ENABLED"
  supported_identity_providers         = ["COGNITO"]
  generate_secret                      = true
}

# Replacement for functional_tests_client_ccp_uat (credentials rotation, LASB-5184).
# Delete the original client once the functional tests are using this one.
resource "aws_cognito_user_pool_client" "functional_tests_client_ccp_uat_v2" {
  name                                 = var.cognito_user_pool_functional_tests_name_uat_v2
  user_pool_id                         = aws_cognito_user_pool.ccp_user_pool.id
  explicit_auth_flows                  = ["ALLOW_REFRESH_TOKEN_AUTH"]
  allowed_oauth_flows                  = ["client_credentials"]
  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_scopes                 = aws_cognito_resource_server.ccp_resource_server.scope_identifiers
  prevent_user_existence_errors        = "ENABLED"
  supported_identity_providers         = ["COGNITO"]
  generate_secret                      = true
}