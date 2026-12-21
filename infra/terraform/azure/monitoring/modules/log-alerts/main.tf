resource "azurerm_monitor_scheduled_query_rules_alert_v2" "http5xx" {
  name                    = "alert-${var.app_service_name}-central-http5xx-log"
  resource_group_name     = var.resource_group_name
  location                = var.location
  display_name            = "alert-${var.app_service_name}-central-http5xx-log"
  description             = "Central Log Analytics alert for App Service HTTP 5xx responses."
  scopes                  = [var.log_analytics_workspace_id]
  severity                = 2
  enabled                 = true
  evaluation_frequency    = "PT5M"
  window_duration         = "PT5M"
  auto_mitigation_enabled = true
  tags                    = var.tags

  criteria {
    query = <<-KQL
      AppServiceHTTPLogs
      | where TimeGenerated > ago(5m)
      | where _ResourceId =~ "${var.app_service_id}"
      | where ScStatus >= 500
      | summarize FailureCount = count() by _ResourceId
    KQL

    time_aggregation_method = "Total"
    metric_measure_column   = "FailureCount"
    operator                = "GreaterThan"
    threshold               = var.http5xx_threshold
    resource_id_column      = "_ResourceId"

    failing_periods {
      minimum_failing_periods_to_trigger_alert = 1
      number_of_evaluation_periods             = 1
    }
  }

  action {
    action_groups = [var.action_group_id]
  }
}
