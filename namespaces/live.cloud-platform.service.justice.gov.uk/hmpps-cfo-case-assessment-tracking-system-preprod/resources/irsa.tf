module "irsa" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-irsa?ref=2.1.0"

  # EKS configuration
  eks_cluster_name = var.eks_cluster_name

  # IRSA configuration
  service_account_name = var.namespace
  namespace            = var.namespace # this is also used as a tag

  role_policy_arns = {
    s3                      = module.s3_bucket.irsa_policy_arn
    sqlserver_backup_s3     = module.sqlserver_backup_s3_bucket.irsa_policy_arn
    rds_mssql               = module.rds_mssql.irsa_policy_arn
    elasticache             = module.elasticache_redis.irsa_policy_arn
    list_prod_backup_bucket = aws_iam_policy.list_prod_backup_bucket.arn
    read_prod_files_bucket  = aws_iam_policy.read_prod_files_bucket.arn
    s3_migrate_source       = aws_iam_policy.s3_migrate_source.arn
  }

  # Tags
  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
}