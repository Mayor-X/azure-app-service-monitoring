resource "random_uuid" "workbook" {}

locals {
  workbook_data = {
    version = "Notebook/1.0"
    items = [
      {
        type = 1
        content = {
          json = "# ${var.display_name}\n\nMonitoring workbook for the selected App Service baseline."
        }
        name = "title"
      },
      {
        type = 3
        content = {
          version      = "KqlItem/1.0"
          query        = "AppServiceHTTPLogs\n| where TimeGenerated > ago(24h)\n| where _ResourceId =~ \"${var.app_service_id}\"\n| summarize Requests=count(), Failures=countif(ScStatus >= 500), AvgTimeMs=avg(TimeTaken) by bin(TimeGenerated, 30m)\n| render timechart"
          size         = 0
          title        = "Requests, failures, and response time"
          queryType    = 0
          resourceType = "microsoft.operationalinsights/workspaces"
        }
        name = "requests-chart"
      }
    ]
    isLocked = false
    fallbackResourceIds = [
      var.log_analytics_workspace_id
    ]
  }
}

resource "azurerm_application_insights_workbook" "this" {
  name                = random_uuid.workbook.result
  resource_group_name = var.resource_group_name
  location            = var.location
  display_name        = var.display_name
  source_id           = lower(var.log_analytics_workspace_id)
  category            = "workbook"
  data_json           = jsonencode(local.workbook_data)
  tags                = var.tags
}
