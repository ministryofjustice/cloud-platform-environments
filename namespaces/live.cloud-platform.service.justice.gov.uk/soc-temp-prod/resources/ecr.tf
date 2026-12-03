locals {
  ecr_lifecycle_policy = <<EOF
  {
    "rules": [
      {
          "rulePriority": 1,
          "description": "Keep the newest 20 temp-prod images and mark the rest for expiration",
          "selection": {
              "tagStatus": "tagged",
              "tagPrefixList": ["temp-prod"],
              "countType": "imageCountMoreThan",
              "countNumber": 20
          },
          "action": {
              "type": "expire"
          }
      },
      {
          "rulePriority": 2,
          "description": "Expire sha build images older than 365 days",
          "selection": {
              "tagStatus": "tagged",
              "tagPrefixList": ["sha-"],
              "countType": "sinceImagePushed",
              "countUnit": "days",
              "countNumber": 365
          },
          "action": {
              "type": "expire"
          }
      },
      {
          "rulePriority": 3,
          "description": "Expire untagged images older than 90 days",
          "selection": {
              "tagStatus": "untagged",
              "countType": "sinceImagePushed",
              "countUnit": "days",
              "countNumber": 90
          },
          "action": {
              "type": "expire"
          }
      }
    ]
  }
  EOF
}

module "ecr_reporting" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-ecr-credentials?ref=8.0.2"

  repo_name = "${var.namespace}-reporting-ecr"

  # enable the oidc implementation for github
  oidc_providers        = ["github"]
  github_repositories   = ["SOCReporting"]
  deletion_protection   = false
  github_actions_prefix = "TEMP_PROD"

  lifecycle_policy = local.ecr_lifecycle_policy

  # Tags
  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name # also used for naming the container repository
  namespace              = var.namespace # also used for creating a Kubernetes ConfigMap
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
}

module "ecr_entry" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-ecr-credentials?ref=8.0.2"

  repo_name = "${var.namespace}-entry-ecr"

  oidc_providers        = ["github"]
  github_repositories   = ["SOCEntry"]
  deletion_protection   = false
  github_actions_prefix = "TEMP_PROD"

  lifecycle_policy = local.ecr_lifecycle_policy

  # Tags
  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  namespace              = var.namespace
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
}

resource "kubernetes_secret" "ecr_reporting" {
  metadata {
    name      = "ecr-repo-${var.namespace}-reporting"
    namespace = var.namespace
  }

  data = {
    repo_arn = module.ecr_reporting.repo_arn
    repo_url = module.ecr_reporting.repo_url
  }
}

resource "kubernetes_secret" "ecr_entry" {
  metadata {
    name      = "ecr-repo-${var.namespace}-entry"
    namespace = var.namespace
  }

  data = {
    repo_arn = module.ecr_entry.repo_arn
    repo_url = module.ecr_entry.repo_url
  }
}
