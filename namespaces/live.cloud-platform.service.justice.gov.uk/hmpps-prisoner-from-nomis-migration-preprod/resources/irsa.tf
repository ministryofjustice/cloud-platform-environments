# Add the names of the SQS which the app needs permissions to access.
# The value of each item should be the namespace where the SQS was created.
# This information is used to collect the IAM policies which are used by the IRSA module.
locals {
  sqs_queues = {
    "Digital-Prison-Services-preprod-hmpps_audit_queue" = "hmpps-audit-preprod"
  }
  sns_topics = {
    "cloud-platform-Digital-Prison-Services-15b2b4a6af7714848baeaf5f41c85fcd" = "hmpps-domain-events-preprod"
  }
  sqs_policies = {for item in data.aws_ssm_parameter.irsa_policy_arns : item.name => item.value}
  sns_policies = {for item in data.aws_ssm_parameter.irsa_policy_arns_sns : item.name => item.value }
}

data "aws_iam_policy_document" "combined_local_sqs_migration" {
  version = "2012-10-17"
  statement {
    sid       = "hmppsPrisonerFromNomisMigrationSqs"
    effect    = "Allow"
    actions   = ["sqs:*"]
    resources = [
      module.migration_appointments_queue.sqs_arn,
      module.migration_appointments_dead_letter_queue.sqs_arn,
      module.migration_visits_queue.sqs_arn,
      module.migration_visits_dead_letter_queue.sqs_arn,
      module.migration_activities_queue.sqs_arn,
      module.migration_activities_dead_letter_queue.sqs_arn,
      module.migration_advances_queue.sqs_arn,
      module.migration_advances_dead_letter_queue.sqs_arn,
      module.migration_agencyregisters_queue.sqs_arn,
      module.migration_agencyregisters_dead_letter_queue.sqs_arn,
      module.migration_legalstatus_queue.sqs_arn,
      module.migration_legalstatus_dead_letter_queue.sqs_arn,
      module.migration_allocations_queue.sqs_arn,
      module.migration_allocations_dead_letter_queue.sqs_arn,
      module.migration_courtmovements_queue.sqs_arn,
      module.migration_courtmovements_dead_letter_queue.sqs_arn,
      module.migration_courtsentencing_queue.sqs_arn,
      module.migration_courtsentencing_dead_letter_queue.sqs_arn,
      module.migration_coreperson_queue.sqs_arn,
      module.migration_coreperson_dead_letter_queue.sqs_arn,
      module.migration_csra_queue.sqs_arn,
      module.migration_csra_dead_letter_queue.sqs_arn,
      module.migration_externalmovements_queue.sqs_arn,
      module.migration_externalmovements_dead_letter_queue.sqs_arn,
      module.migration_personlocations_queue.sqs_arn,
      module.migration_personlocations_dead_letter_queue.sqs_arn,
      module.migration_calculatereleasedates_queue.sqs_arn,
      module.migration_calculatereleasedates_dead_letter_queue.sqs_arn,
      module.migration_finance_queue.sqs_arn,
      module.migration_finance_dead_letter_queue.sqs_arn,
      module.migration_prisonbalance_queue.sqs_arn,
      module.migration_prisonbalance_dead_letter_queue.sqs_arn,
      module.migration_prisonerbalance_queue.sqs_arn,
      module.migration_prisonerbalance_dead_letter_queue.sqs_arn,
      module.migration_property_queue.sqs_arn,
      module.migration_property_dead_letter_queue.sqs_arn,
      module.migration_staff_queue.sqs_arn,
      module.migration_staff_dead_letter_queue.sqs_arn,
      module.migration_bedassignment_queue.sqs_arn,
      module.migration_bedassignment_dead_letter_queue.sqs_arn,
      module.migration_transfermovements_queue.sqs_arn,
      module.migration_transfermovements_dead_letter_queue.sqs_arn,
      module.migration_releaseschedules_queue.sqs_arn,
      module.migration_releaseschedules_dead_letter_queue.sqs_arn,
    ]
  }
}

resource "aws_iam_policy" "combined_local_sqs_migration" {
  policy = data.aws_iam_policy_document.combined_local_sqs_migration.json
  tags   = local.default_tags
}

data "aws_iam_policy_document" "combined_local_sqs_events" {
  version = "2012-10-17"
  statement {
    sid       = "hmppsPrisonerFromNomisEventSqs"
    effect    = "Allow"
    actions   = ["sqs:*"]
    resources = [
      module.prisoner_from_nomis_locations_queue.sqs_arn,
      module.prisoner_from_nomis_locations_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_sentencing_queue.sqs_arn,
      module.prisoner_from_nomis_sentencing_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_visits_queue.sqs_arn,
      module.prisoner_from_nomis_visits_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_alerts_queue.sqs_arn,
      module.prisoner_from_nomis_alerts_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_casenotes_queue.sqs_arn,
      module.prisoner_from_nomis_casenotes_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_coreperson_queue.sqs_arn,
      module.prisoner_from_nomis_coreperson_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_csra_queue.sqs_arn,
      module.prisoner_from_nomis_csra_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_finance_queue.sqs_arn,
      module.prisoner_from_nomis_finance_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_courtsentencing_queue.sqs_arn,
      module.prisoner_from_nomis_courtsentencing_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_personalrelationships_queue.sqs_arn,
      module.prisoner_from_nomis_personalrelationships_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_personalrelationships_domain_queue.sqs_arn,
      module.prisoner_from_nomis_personalrelationships_domain_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_personcontacts_domain_queue.sqs_arn,
      module.prisoner_from_nomis_personcontacts_domain_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_prisonerrestrictions_domain_queue.sqs_arn,
      module.prisoner_from_nomis_prisonerrestrictions_domain_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_property_queue.sqs_arn,
      module.prisoner_from_nomis_property_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_organisations_queue.sqs_arn,
      module.prisoner_from_nomis_organisations_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_staff_queue.sqs_arn,
      module.prisoner_from_nomis_staff_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_visitbalance_queue.sqs_arn,
      module.prisoner_from_nomis_visitbalance_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_externalmovements_queue.sqs_arn,
      module.prisoner_from_nomis_externalmovements_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_courtmovements_queue.sqs_arn,
      module.prisoner_from_nomis_courtmovements_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_transfermovements_queue.sqs_arn,
      module.prisoner_from_nomis_transfermovements_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_releaseschedules_queue.sqs_arn,
      module.prisoner_from_nomis_releaseschedules_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_officialvisits_queue.sqs_arn,
      module.prisoner_from_nomis_officialvisits_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_bedassignment_queue.sqs_arn,
      module.prisoner_from_nomis_bedassignment_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_agencyregisters_queue.sqs_arn,
      module.prisoner_from_nomis_agencyregisters_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_legalstatus_queue.sqs_arn,
      module.prisoner_from_nomis_legalstatus_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_personlocations_queue.sqs_arn,
      module.prisoner_from_nomis_personlocations_dead_letter_queue.sqs_arn,
      module.prisoner_from_nomis_calculatereleasedates_queue.sqs_arn,
      module.prisoner_from_nomis_calculatereleasedates_dead_letter_queue.sqs_arn,
    ]
  }
}

resource "aws_iam_policy" "combined_local_sqs_events" {
  policy = data.aws_iam_policy_document.combined_local_sqs_events.json
  tags   = local.default_tags
}

module "irsa" {
  source = "github.com/ministryofjustice/cloud-platform-terraform-irsa?ref=2.1.0"

  eks_cluster_name     = var.eks_cluster_name
  namespace            = var.namespace
  service_account_name = "hmpps-prisoner-from-nomis-migration"
  role_policy_arns     = merge(
    local.sqs_policies,
    local.sns_policies,
    { combined_local_sqs_migration = aws_iam_policy.combined_local_sqs_migration.arn },
    { combined_local_sqs_events = aws_iam_policy.combined_local_sqs_events.arn },
  )
  # Tags
  business_unit          = var.business_unit
  application            = var.application
  is_production          = var.is_production
  team_name              = var.team_name
  environment_name       = var.environment
  infrastructure_support = var.infrastructure_support
}

data "aws_ssm_parameter" "irsa_policy_arns" {
  for_each = local.sqs_queues
  name     = "/${each.value}/sqs/${each.key}/irsa-policy-arn"
}

data "aws_ssm_parameter" "irsa_policy_arns_sns" {
  for_each = local.sns_topics
  name     = "/${each.value}/sns/${each.key}/irsa-policy-arn"
}

