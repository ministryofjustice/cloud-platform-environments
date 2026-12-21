
locals {
  namespaces = toset([
    "court-probation-dev",
    "create-and-vary-a-licence-dev",
    "create-and-vary-a-licence-test1",
    "create-and-vary-a-licence-test2",
    "hmpps-activities-management-dev",
    "hmpps-arns-assessment-platform-dev",
    "hmpps-assess-risks-and-needs-dev",
    "hmpps-assess-risks-and-needs-integrations-dev",
    "hmpps-assess-risks-and-needs-integrations-test",
    "hmpps-assessments-dev",
    "hmpps-auth-dev",
    "hmpps-auth-stage",
    "hmpps-book-a-video-link-dev",
    "hmpps-book-secure-move-frontend-staging",
    "hmpps-community-accommodation-dev",
    "hmpps-community-payback-dev",
    "hmpps-community-payback-test",
    "hmpps-contacts-dev",
    "hmpps-court-cases-release-dates-dev",
    "hmpps-court-register-dev",
    "hmpps-digital-prison-reporting-mi-dev",
    "hmpps-digital-prison-reporting-mi-test",
    "hmpps-digital-prison-services-dev",
    "hmpps-document-management-dev",
    "hmpps-education-and-work-plan-dev",
    "hmpps-education-employment-dev",
    "hmpps-electronic-monitoring-data-insights-dev",
    "hmpps-electronic-monitoring-datastore-dev",
    "hmpps-esupervision-dev",
    "hmpps-external-users-api-dev",
    "hmpps-incentives-dev",
    "hmpps-incident-reporting-dev",
    "hmpps-integration-api-dev",
    "hmpps-jobs-board-dev",
    "hmpps-jobs-board-reporting-dev",
    "hmpps-learner-records-dev",
    "hmpps-locations-inside-prison-dev",
    "hmpps-manage-adjudications-api-dev",
    "hmpps-manage-adjudications-dev",
    "hmpps-manage-and-deliver-accredited-programmes-dev",
    "hmpps-manage-users-dev",
    "hmpps-managing-prisoner-apps-dev",
    "hmpps-managing-prisoner-apps-staging",
    "hmpps-non-associations-dev",
    "hmpps-pin-phone-dev",
    "hmpps-pin-phone-test",
    "hmpps-digital-canteen-dev",
    "hmpps-digital-canteen-test",
    "hmpps-prison-roll-count-dev",
    "hmpps-prisoner-cell-allocation-dev",
    "hmpps-prisoner-pay-dev",
    "hmpps-prisoner-finance-dev",
    "hmpps-prisoner-finance-sync-dev",
    "hmpps-prisoner-from-nomis-migration-dev",
    "hmpps-prisoner-profile-dev",
    "hmpps-probation-mi-ui-dev",
    "hmpps-probation-mi-ui-test",
    "hmpps-prisoner-monies-dev",
    "hmpps-public-protection-in-prisons-dev",
    "hmpps-registers-dev",
    "hmpps-restricted-patients-dev",
    "hmpps-subject-access-request-dev",
    "hmpps-support-additional-needs-dev",
    "hmpps-templates-dev",
    "hmpps-welcome-to-prison-dev",
    "hmpps-workload-dev",
    "licences-dev",
    "make-recall-decision-dev",
    "offender-categorisation-dev",
    "offender-management-staging",
    "prisoner-content-hub-development",
    "visit-someone-in-prison-frontend-svc-dev",
    "visit-someone-in-prison-frontend-svc-staging",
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
