locals {
  default_tags = {
    business-unit          = var.business_unit
    application            = var.application
    is-production          = var.is_production
    environment-name       = var.environment
    owner                  = var.team_name
    infrastructure-support = var.infrastructure_support
    namespace              = var.namespace
  }

  clients = [
    "ctrlo",
    "heartbeat",
    "event-service",
    "moj-pes",
    "meganexus",
    "pnd",
    "pmcphee",
    "smoke-test",
    "smartinbox",
    "prisonerfacing",
    "enhanced-reception-checks",
    "community-campus",
    "serco-up3",
  ]

  client_queues = {
    meganexus = module.event_plp_queue.sqs_name
    pnd       = module.event_pnd_queue.sqs_name
    cats      = module.event_cats_queue.sqs_name
    ctrlo     = module.event_ctrlo_queue.sqs_name
    enhanced-reception-checks = module.event_enhanced_reception_checks_queue.sqs_name
  }
}
