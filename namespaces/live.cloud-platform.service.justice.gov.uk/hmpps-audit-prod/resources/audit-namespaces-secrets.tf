
locals {
  namespaces = toset([
    "court-probation-prod",
    "create-and-vary-a-licence-prod",
    "hmpps-activities-management-prod",
    "hmpps-arns-assessment-platform-prod",
    "hmpps-assess-risks-and-needs-integrations-prod",
    "hmpps-assess-risks-and-needs-prod",
    "hmpps-assessments-prod",
    "hmpps-book-a-video-link-prod",
    "hmpps-book-secure-move-frontend-production",
    "hmpps-community-accommodation-prod",
    "hmpps-community-payback-prod",
    "hmpps-contacts-prod",
    "hmpps-court-cases-release-dates-prod",
    "hmpps-digital-canteen-prod",
    "hmpps-digital-prison-reporting-mi-prod",
    "hmpps-probation-mi-ui-prod",
    "hmpps-digital-prison-services-prod",
    "hmpps-education-and-work-plan-prod",
    "hmpps-education-employment-prod",
    "hmpps-electronic-monitoring-data-insights-prod",
    "hmpps-electronic-monitoring-datastore-prod",
    "hmpps-esupervision-prod",
    "hmpps-external-users-api-prod",
    "hmpps-auth-prod",
    "hmpps-incentives-prod",
    "hmpps-incident-reporting-prod",
    "hmpps-integration-api-prod",
    "hmpps-jobs-board-prod",
    "hmpps-jobs-board-reporting-prod",
    "hmpps-learner-records-prod",
    "hmpps-locations-inside-prison-prod",
    "hmpps-manage-and-deliver-accredited-programmes-prod",
    "hmpps-manage-adjudications-api-prod",
    "hmpps-manage-adjudications-prod",
    "hmpps-manage-users-prod",
    "hmpps-managing-prisoner-apps-prod",
    "hmpps-non-associations-prod",
    "hmpps-prison-roll-count-prod",
    "hmpps-prisoner-cell-allocation-prod",
    "hmpps-prisoner-from-nomis-migration-prod",
    "hmpps-prisoner-profile-prod",
    "hmpps-prisoner-finance-prod",
    "hmpps-prisoner-finance-sync-prod",
    "hmpps-registers-prod",
    "hmpps-restricted-patients-prod",
    "hmpps-subject-access-request-prod",
    "hmpps-support-additional-needs-prod",
    "hmpps-welcome-people-to-prison-prod",
    "hmpps-workload-prod",
    "licences-prod",
    "make-recall-decision-prod",
    "offender-categorisation-prod",
    "offender-management-production",
    "prisoner-content-hub-production",
    "visit-someone-in-prison-frontend-svc-prod"
  ])
}

resource "kubernetes_secret" "hmpps_audit_sqs_secret" {
  for_each = local.namespaces
  metadata {
    name      = "sqs-hmpps-audit-secret"
    namespace = each.value
  }

  data = {
    sqs_queue_url  = module.hmpps_audit_queue.sqs_id
    sqs_queue_arn  = module.hmpps_audit_queue.sqs_arn
    sqs_queue_name = module.hmpps_audit_queue.sqs_name
  }
}
