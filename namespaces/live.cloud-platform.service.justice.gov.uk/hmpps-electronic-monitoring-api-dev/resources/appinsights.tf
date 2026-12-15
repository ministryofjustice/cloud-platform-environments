data "aws_ssm_parameter" "application_insights_key" {
  name = "/application_insights/key-dev"
}

resource "kubernetes_secret" "application_insights" {
  metadata {
    name      = "hmpps-electronic-monitoring-api-application-insights"
    namespace = var.namespace
  }

  data = {
    APPINSIGHTS_INSTRUMENTATIONKEY        = data.aws_ssm_parameter.application_insights_key.value
    APPLICATIONINSIGHTS_CONNECTION_STRING = "InstrumentationKey=${data.aws_ssm_parameter.application_insights_key.value}"
  }
}
