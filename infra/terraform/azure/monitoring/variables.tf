variable "monitoring_resource_group_name" {
  description = "Resource group where monitoring resources such as Log Analytics, alerts, action groups, and workbooks are created or referenced."
  type        = string
}

variable "app_service_resource_group_name" {
  description = "Default resource group for monitored App Services without a resource group override."
  type        = string
}

variable "app_service_resource_group_overrides" {
  description = "Map of monitored App Service names to resource groups in the same subscription, overriding the default resource group."
  type        = map(string)
  default     = {}
}

variable "location" {
  description = "Azure region, for example ukwest or uksouth."
  type        = string
}

variable "app_service_name" {
  description = "Existing App Service name to monitor when app_service_names is empty."
  type        = string
}

variable "app_service_names" {
  description = "Existing App Service names to monitor. Apps outside the default resource group need an entry in app_service_resource_group_overrides."
  type        = list(string)
  default     = []
}

variable "create_log_analytics_workspace" {
  description = "Create a Log Analytics Workspace for this monitoring baseline. Set false to use an existing workspace ID."
  type        = bool
  default     = true
}

variable "log_analytics_workspace_name" {
  description = "Log Analytics Workspace name to create when create_log_analytics_workspace is true."
  type        = string
  default     = "law-example-monitoring-test"
}

variable "existing_log_analytics_workspace_id" {
  description = "Existing Log Analytics Workspace resource ID. Required when create_log_analytics_workspace is false."
  type        = string
  default     = ""
}

variable "log_analytics_retention_in_days" {
  description = "Log Analytics data retention in days."
  type        = number
  default     = 30
}

variable "log_analytics_daily_quota_gb" {
  description = "Daily ingestion quota in GB. Use -1 for no cap."
  type        = number
  default     = 1
}

variable "create_action_group" {
  description = "Create a new email Action Group. Set false to use an existing Action Group ID."
  type        = bool
  default     = false
}

variable "existing_action_group_id" {
  description = "Existing Azure Monitor Action Group resource ID. Required when create_action_group is false."
  type        = string
  default     = ""
}

variable "existing_action_group_name" {
  description = "Existing Azure Monitor Action Group name. Used when create_action_group is false and existing_action_group_id is not supplied."
  type        = string
  default     = ""
}

variable "action_group_name" {
  description = "Action Group name to create when create_action_group is true."
  type        = string
  default     = "ag-example-monitoring-email"
}

variable "action_group_short_name" {
  description = "Short display name for the Action Group. Azure requires 12 characters or fewer."
  type        = string
  default     = "DemoMon"
}

variable "action_group_email_address" {
  description = "Single email address that should receive alert notifications when create_action_group is true. Prefer action_group_email_addresses for multiple receivers."
  type        = string
  default     = ""
}

variable "action_group_email_addresses" {
  description = "Email addresses that should receive alert notifications when create_action_group is true."
  type        = list(string)
  default     = []
}

variable "application_insights_mode" {
  description = "Application Insights mode: none, existing, or create."
  type        = string
  default     = "none"

  validation {
    condition     = contains(["none", "existing", "create"], var.application_insights_mode)
    error_message = "application_insights_mode must be one of: none, existing, create."
  }
}

variable "application_insights_name" {
  description = "Application Insights resource name. Required when application_insights_mode is create."
  type        = string
  default     = ""
}

variable "existing_application_insights_id" {
  description = "Existing Application Insights resource ID. Required when application_insights_mode is existing."
  type        = string
  default     = ""
}

variable "existing_application_insights_name" {
  description = "Existing Application Insights resource name. Used when application_insights_mode is existing and existing_application_insights_id is not supplied."
  type        = string
  default     = ""
}

variable "application_insights_retention_in_days" {
  description = "Application Insights retention in days when creating a new resource."
  type        = number
  default     = 90
}

variable "application_insights_sampling_percentage" {
  description = "Application Insights sampling percentage when creating a new resource."
  type        = number
  default     = 100
}

variable "enable_diagnostic_settings" {
  description = "Enable App Service diagnostic settings to Log Analytics."
  type        = bool
  default     = true
}

variable "enable_app_service_alerts" {
  description = "Enable App Service metric alerts."
  type        = bool
  default     = true
}

variable "enable_log_alerts" {
  description = "Enable centralized Log Analytics query alerts."
  type        = bool
  default     = true
}

variable "enable_workbook" {
  description = "Enable the shared Azure Monitor Workbook."
  type        = bool
  default     = true
}

variable "enable_availability_test" {
  description = "Enable Application Insights Standard availability test. Requires application_insights_mode to be existing or create."
  type        = bool
  default     = false
}

variable "availability_test_name" {
  description = "Availability test name."
  type        = string
  default     = ""
}

variable "availability_test_url" {
  description = "Public URL checked by the availability test."
  type        = string
  default     = ""
}

variable "availability_test_frequency" {
  description = "How often the availability test runs, in seconds."
  type        = number
  default     = 300
}

variable "availability_test_timeout" {
  description = "Availability test timeout, in seconds."
  type        = number
  default     = 120
}

variable "availability_failed_location_count" {
  description = "Number of failed locations required before the availability alert fires."
  type        = number
  default     = 3
}

variable "availability_test_locations" {
  description = "Availability test locations. Microsoft recommends at least five locations."
  type        = list(string)
  default = [
    "emea-ru-msa-edge",
    "emea-se-sto-edge",
    "emea-gb-db3-azr",
    "emea-nl-ams-azr",
    "us-va-ash-azr"
  ]
}

variable "health_check_threshold" {
  description = "App Service health check status threshold."
  type        = number
  default     = 100
}

variable "http5xx_threshold" {
  description = "Total HTTP 5xx responses in the alert window."
  type        = number
  default     = 5
}

variable "average_response_time_threshold_seconds" {
  description = "Average response time threshold in seconds."
  type        = number
  default     = 3
}

variable "excessive_requests_threshold" {
  description = "Total requests in the alert window. Tune this after observing normal traffic."
  type        = number
  default     = 100
}

variable "workbook_display_name" {
  description = "Workbook display name."
  type        = string
  default     = "App Service Monitoring"
}

variable "existing_workbook_id" {
  description = "Existing workbook resource ID. Informational only when enable_workbook is false."
  type        = string
  default     = ""
}

variable "existing_workbook_display_name" {
  description = "Existing workbook display name. Informational only when enable_workbook is false."
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to apply to resources created by this deployment."
  type        = map(string)
  default = {
    workload  = "monitoring"
    managedBy = "terraform"
  }
}
