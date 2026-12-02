module "hmpps_knowledge_base_opensearch" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-opensearch?ref=1.8.1"

  application            = var.application
  business_unit          = var.business_unit
  eks_cluster_name       = var.eks_cluster_name
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
  is_production          = var.is_production
  namespace              = var.namespace
  team_name              = var.team_name
  vpc_name               = var.vpc_name

  engine_version               = "OpenSearch_3.7"
  auto_software_update_enabled = true

  snapshot_bucket_arn = module.hmpps_knowledge_base_opensearch_snapshot_bucket.bucket_arn

  # Non-production sizing, as recommended by the Cloud Platform guide
  cluster_config = {
    instance_count = 2
    instance_type  = "t3.small.search"
  }

  ebs_options = {
    volume_size = 10
  }

  providers = {
    aws = aws.london
  }
}

module "hmpps_knowledge_base_opensearch_snapshot_bucket" {
  source                 = "github.com/ministryofjustice/cloud-platform-terraform-s3-bucket?ref=5.3.1"
  team_name              = var.team_name
  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
  namespace              = var.namespace

  providers = {
    aws = aws.london
  }
}

resource "kubernetes_secret" "hmpps_knowledge_base_opensearch" {
  metadata {
    name      = "hmpps-knowledge-base-opensearch"
    namespace = var.namespace
  }

  data = {
    url = module.hmpps_knowledge_base_opensearch.proxy_url
  }
}
