variable "app_service_id" {
  type = string
}

variable "log_analytics_workspace_id" {
  type = string
}

variable "name" {
  type    = string
  default = "diag-appservice-loganalytics"
}

variable "log_categories" {
  type = list(string)
  default = [
    "AppServiceHTTPLogs",
    "AppServiceAppLogs",
    "AppServiceConsoleLogs",
    "AppServicePlatformLogs",
    "AppServiceAuditLogs"
  ]
}
