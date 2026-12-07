
locals {
  namespaces = toset([
    "court-probation-preprod",
    "create-and-vary-a-licence-preprod",
    "hmpps-activities-management-preprod",
    "hmpps-arns-assessment-platform-preprod",
    "hmpps-assess-risks-and-needs-integrations-preprod",
    "hmpps-assess-risks-and-needs-preprod",
    "hmpps-assessments-preprod",
    "hmpps-book-a-video-link-preprod",
    "hmpps-book-secure-move-frontend-preprod",
    "hmpps-community-accommodation-preprod",
    "hmpps-community-payback-preprod",
    "hmpps-contacts-preprod",
    "hmpps-court-cases-release-dates-preprod",
    "hmpps-digital-canteen-preprod",
    "hmpps-digital-prison-reporting-mi-preprod",
    "hmpps-probation-mi-ui-preprod",
    "hmpps-digital-prison-services-preprod",
    "hmpps-education-and-work-plan-preprod",
    "hmpps-education-employment-preprod",
    "hmpps-electronic-monitoring-data-insights-preprod",
    "hmpps-electronic-monitoring-datastore-preprod",
    "hmpps-esupervision-preprod",
    "hmpps-external-users-api-preprod",
    "hmpps-auth-preprod",
    "hmpps-incentives-preprod",
    "hmpps-incident-reporting-preprod",
    "hmpps-integration-api-preprod",
    "hmpps-jobs-board-preprod",
    "hmpps-jobs-board-reporting-preprod",
    "hmpps-learner-records-preprod",
    "hmpps-locations-inside-prison-preprod",
    "hmpps-manage-adjudications-api-preprod",
    "hmpps-manage-adjudications-preprod",
    "hmpps-manage-and-deliver-accredited-programmes-preprod",
    "hmpps-manage-users-preprod",
    "hmpps-managing-prisoner-apps-preprod",
    "hmpps-non-associations-preprod",
    "hmpps-prison-roll-count-preprod",
    "hmpps-prisoner-cell-allocation-preprod",
    "hmpps-prisoner-from-nomis-migration-preprod",
    "hmpps-prisoner-profile-preprod",
    "hmpps-prisoner-finance-preprod",
    "hmpps-prisoner-finance-sync-preprod",
    "hmpps-registers-preprod",
    "hmpps-restricted-patients-preprod",
    "hmpps-subject-access-request-preprod",
    "hmpps-support-additional-needs-preprod",
    "hmpps-welcome-people-to-prison-preprod",
    "hmpps-workload-preprod",
    "licences-preprod",
    "make-recall-decision-preprod",
    "offender-categorisation-preprod",
    "offender-management-preprod",
    "visit-someone-in-prison-frontend-svc-preprod"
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
