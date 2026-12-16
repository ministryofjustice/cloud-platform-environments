variable "vpc_name" {
  description = "VPC name used by the RDS instance"
  type        = string
}

variable "kubernetes_cluster" {
  description = "Kubernetes cluster name for references to secrets for service accounts"
  type        = string
}

variable "application" {
  description = "Name of the application being deployed"
  type        = string
  default     = "Artifactory Registry"
}

variable "namespace" {
  description = "Name of the namespace these resources are part of"
  type        = string
  default     = "registry-prod"
}

variable "service_area" {
  description = "Service area responsible for this service"
  type        = string
  default     = "Justice Engineering"
}

variable "business_unit" {
  description = "Area of the MoJ responsible for this service"
  type        = string
  default     = "Platforms"
}

variable "team_name" {
  description = "Name of the development team responsible for this service"
  type        = string
  default     = "devx-engineering-platform"
}

variable "environment" {
  description = "Name of the environment type for this service"
  type        = string
  default     = "production"
}

variable "infrastructure_support" {
  description = "Email address of the team responsible for this service"
  type        = string
  default     = "developerexperienceteam@justice.gov.uk"
}

variable "is_production" {
  description = "Whether this environment type is production or not"
  type        = string
  default     = "true"
}

variable "slack_channel" {
  description = "Slack channel for the team responsible for this service"
  type        = string
  default     = "developer-experience"
}

variable "github_owner" {
  description = "GitHub organisation used by the service account module"
  type        = string
  default     = "ministryofjustice"
}

variable "github_token" {
  description = "Token used by the GitHub Terraform provider"
  type        = string
  sensitive   = true
  default     = ""
}
