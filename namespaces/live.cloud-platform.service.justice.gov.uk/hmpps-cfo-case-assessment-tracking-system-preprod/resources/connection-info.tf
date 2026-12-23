# Non-sensitive connection details, readable with the built-in `view` role.
# Credentials (passwords, auth tokens) must stay in the *-output secrets.
resource "kubernetes_config_map" "connection_info" {
  metadata {
    name      = "connection-info"
    namespace = var.namespace
  }

  data = {
    rds_instance_address    = module.rds_mssql.rds_instance_address
    rds_instance_endpoint   = module.rds_mssql.rds_instance_endpoint
    s3_bucket_name          = module.s3_bucket.bucket_name
    s3_bucket_arn           = module.s3_bucket.bucket_arn
    backup_bucket_name      = module.sqlserver_backup_s3_bucket.bucket_name
    backup_bucket_arn       = module.sqlserver_backup_s3_bucket.bucket_arn
    prod_backup_bucket_name = local.prod_backup_bucket_name
    prod_backup_bucket_arn  = local.prod_backup_bucket_arn
    prod_files_bucket_name  = local.prod_files_bucket_name
    prod_files_bucket_arn   = local.prod_files_bucket_arn
    redis_primary_endpoint  = module.elasticache_redis.primary_endpoint_address
    redis_replication_group = module.elasticache_redis.replication_group_id
  }
}
