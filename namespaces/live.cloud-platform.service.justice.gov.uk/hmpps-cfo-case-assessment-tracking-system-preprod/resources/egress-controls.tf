# Deploys Envoy HTTPS forward proxy and creates proxy environment secret.
# For guidance see: https://tech-docs.hmpps.service.justice.gov.uk/how-to-guides/retrofitting-egress-controls-with-envoy-proxy

module "hmpps_egress_controls" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-hmpps-egress-controls?ref=0.0.13"

  enable_envoy_setup     = true
  enable_egress_controls = true

  namespace = var.namespace
  vpc_name  = var.vpc_name

  vpc_egress_ports = [
    1433, # RDS - SQL Server
    6379  # Elasticache - Redis
  ]

  envoy_extra_allowed_hosts_exact = concat(local.migration_source_hosts, [ # source buckets for S3 migration (s3-migration.tf)
    "rds.eu-west-2.amazonaws.com",       # Service Pod (i.e. aws rds describe-db-instances ...)
    "elasticache.eu-west-2.amazonaws.com", # Service Pod (i.e. aws elasticache describe-cache-clusters ...)
    "api.notifications.service.gov.uk",  # GOV.UK Notify
    "api.os.uk",                         # Ordnance Survey Places API
    module.sqlserver_backup_s3_bucket.bucket_domain_name, # CATS SQL Server backup bucket
    module.s3_bucket.bucket_domain_name, # CATS document upload/download bucket
    local.prod_files_bucket_host,        # Prod files bucket (read-only, prod-files-restore-access.tf)
    local.prod_backup_bucket_host,       # Prod backup bucket (list-only, prod-backup-restore-access.tf)
    "api.preprod.cfo-data-management-system.service.justice.gov.uk" # CFO Data Management System (DMS)
  ])

}

