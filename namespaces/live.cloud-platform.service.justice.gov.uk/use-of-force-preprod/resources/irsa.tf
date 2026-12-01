module "irsa" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-irsa?ref=2.1.0"

  # EKS configuration
  eks_cluster_name = var.eks_cluster_name

  # IRSA configuration
  service_account_name = var.application
  namespace            = var.namespace # this is also used as a tag

  # Attach the approprate policies using a key => value map
  # If you're using Cloud Platform provided modules (e.g. SNS, S3), these
  # provide an output called `irsa_policy_arn` that can be used.
  role_policy_arns = {
    rds          = module.dps_rds.irsa_policy_arn
    redis        = module.uof_elasticache_redis.irsa_policy_arn
    read_replica = module.dps_rds_replica[0].irsa_policy_arn
    audit_sqs    = data.aws_ssm_parameter.hmpps_audit_queue_irsa_policy.value
  }

  # Tags
  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  environment_name       = var.environment-name
  infrastructure_support = var.infrastructure_support
}

# Lets the front end send page views to the HMPPS Audit queue
data "aws_ssm_parameter" "hmpps_audit_queue_irsa_policy" {
  name = "/hmpps-audit-${var.deployment_environment}/sqs/${local.audit_queue_name}/irsa-policy-arn"
}
