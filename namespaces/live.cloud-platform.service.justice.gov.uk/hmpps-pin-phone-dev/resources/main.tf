terraform {
  backend "s3" {
  }
}

provider "aws" {
  region = "eu-west-2"

  default_tags {
    tags = {
      # see https://user-guide.cloud-platform.service.justice.gov.uk/documentation/getting-started/accessing-the-cloud-console.html
      application   = var.application
      business-unit = var.business_unit
      GithubTeam    = var.team_name
      is-production = var.is_production
      namespace     = var.namespace
      owner         = var.team_name
      service-area  = var.service_area
      slack-channel = var.slack_channel
      source-code   = "github.com/ministryofjustice/cloud-platform-environments"
    }
  }
}

provider "aws" {
  alias  = "london"
  region = "eu-west-2"

  default_tags {
    tags = {
      # see https://user-guide.cloud-platform.service.justice.gov.uk/documentation/getting-started/accessing-the-cloud-console.html
      application   = var.application
      business-unit = var.business_unit
      GithubTeam    = var.team_name
      is-production = var.is_production
      namespace     = var.namespace
      owner         = var.team_name
      service-area  = var.service_area
      slack-channel = var.slack_channel
      source-code   = "github.com/ministryofjustice/cloud-platform-environments"
    }
  }
}

provider "aws" {
  alias  = "ireland"
  region = "eu-west-1"

  default_tags {
    tags = {
      # see https://user-guide.cloud-platform.service.justice.gov.uk/documentation/getting-started/accessing-the-cloud-console.html
      application   = var.application
      business-unit = var.business_unit
      GithubTeam    = var.team_name
      is-production = var.is_production
      namespace     = var.namespace
      owner         = var.team_name
      service-area  = var.service_area
      slack-channel = var.slack_channel
      source-code   = "github.com/ministryofjustice/cloud-platform-environments"
    }
  }
}
provider "github" {
  token = var.github_token
  owner = var.github_owner
}

provider "kubernetes" {}

provider "aws" {
  alias  = "secrets"
  region = "eu-west-2"

  assume_role {
    # Assumes the CP intermediary role (intra-account) which has direct access to the
    # MP secret via a resource-based policy on the secret. This avoids cross-account
    # sts:AssumeRole which is blocked by SCPs on the shared manager-concourse user.
    role_arn     = aws_iam_role.mp_secrets_access.arn
    session_name = "terraform"
  }
}

