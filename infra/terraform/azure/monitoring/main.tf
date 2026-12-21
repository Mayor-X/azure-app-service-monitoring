data "azurerm_client_config" "current" {}

locals {
  subscription_id             = data.azurerm_client_config.current.subscription_id
  monitored_app_service_names = toset(compact(distinct(concat([var.app_service_name], var.app_service_names))))
  app_service_ids = {
    for name in local.monitored_app_service_names :
    name => format(
      "/subscriptions/%s/resourceGroups/%s/providers/Microsoft.Web/sites/%s",
      local.subscription_id,
      lookup(var.app_service_resource_group_overrides, name, var.app_service_resource_group_name),
      name
    )
  }
  primary_app_service_id                   = local.app_service_ids[var.app_service_name]
  effective_log_analytics_workspace_id     = var.create_log_analytics_workspace ? module.log_analytics_workspace[0].id : var.existing_log_analytics_workspace_id
  existing_action_group_id_by_name         = var.existing_action_group_name != "" ? "/subscriptions/${local.subscription_id}/resourceGroups/${var.monitoring_resource_group_name}/providers/Microsoft.Insights/actionGroups/${var.existing_action_group_name}" : ""
  effective_action_group_id                = var.create_action_group ? module.action_group[0].id : (var.existing_action_group_id != "" ? var.existing_action_group_id : local.existing_action_group_id_by_name)
  effective_action_group_email_addresses   = length(var.action_group_email_addresses) > 0 ? var.action_group_email_addresses : compact([var.action_group_email_address])
  existing_application_insights_id_by_name = var.existing_application_insights_name != "" ? "/subscriptions/${local.subscription_id}/resourceGroups/${var.monitoring_resource_group_name}/providers/Microsoft.Insights/components/${var.existing_application_insights_name}" : ""
  effective_application_insights_id = (
    var.application_insights_mode == "create" ? module.app_insights[0].id :
    var.application_insights_mode == "existing" ? (var.existing_application_insights_id != "" ? var.existing_application_insights_id : local.existing_application_insights_id_by_name) :
    ""
  )
  effective_availability_test_name = var.availability_test_name != "" ? var.availability_test_name : "avail-${var.app_service_name}"
}

module "log_analytics_workspace" {
  source = "./modules/log-analytics-workspace"
  count  = var.create_log_analytics_workspace ? 1 : 0

  resource_group_name = var.monitoring_resource_group_name
  location            = var.location
  name                = var.log_analytics_workspace_name
  retention_in_days   = var.log_analytics_retention_in_days
  daily_quota_gb      = var.log_analytics_daily_quota_gb
  tags                = var.tags
}

module "action_group" {
  source = "./modules/action-group"
  count  = var.create_action_group ? 1 : 0

  resource_group_name = var.monitoring_resource_group_name
  name                = var.action_group_name
  short_name          = var.action_group_short_name
  email_addresses     = local.effective_action_group_email_addresses
  tags                = var.tags
}

module "app_insights" {
  source = "./modules/app-insights"
  count  = var.application_insights_mode == "create" ? 1 : 0

  resource_group_name        = var.monitoring_resource_group_name
  location                   = var.location
  name                       = var.application_insights_name
  log_analytics_workspace_id = local.effective_log_analytics_workspace_id
  retention_in_days          = var.application_insights_retention_in_days
  sampling_percentage        = var.application_insights_sampling_percentage
  tags                       = var.tags
}

module "diagnostic_settings" {
  source   = "./modules/diagnostic-settings"
  for_each = var.enable_diagnostic_settings ? local.app_service_ids : {}

  app_service_id             = each.value
  log_analytics_workspace_id = local.effective_log_analytics_workspace_id
}

module "app_service_alerts" {
  source   = "./modules/app-service-alerts"
  for_each = var.enable_app_service_alerts ? local.app_service_ids : {}

  resource_group_name                     = var.monitoring_resource_group_name
  app_service_name                        = each.key
  app_service_id                          = each.value
  action_group_id                         = local.effective_action_group_id
  health_check_threshold                  = var.health_check_threshold
  http5xx_threshold                       = var.http5xx_threshold
  average_response_time_threshold_seconds = var.average_response_time_threshold_seconds
  excessive_requests_threshold            = var.excessive_requests_threshold
  tags                                    = var.tags
}

module "log_alerts" {
  source   = "./modules/log-alerts"
  for_each = var.enable_log_alerts ? local.app_service_ids : {}

  resource_group_name        = var.monitoring_resource_group_name
  location                   = var.location
  app_service_name           = each.key
  app_service_id             = each.value
  log_analytics_workspace_id = local.effective_log_analytics_workspace_id
  action_group_id            = local.effective_action_group_id
  http5xx_threshold          = var.http5xx_threshold
  tags                       = var.tags
}

module "availability_test" {
  source = "./modules/availability-test"
  count  = var.enable_availability_test && var.application_insights_mode != "none" ? 1 : 0

  resource_group_name     = var.monitoring_resource_group_name
  location                = var.location
  name                    = local.effective_availability_test_name
  request_url             = var.availability_test_url
  application_insights_id = local.effective_application_insights_id
  action_group_id         = local.effective_action_group_id
  frequency               = var.availability_test_frequency
  timeout                 = var.availability_test_timeout
  failed_location_count   = var.availability_failed_location_count
  geo_locations           = var.availability_test_locations
  tags                    = var.tags
}

module "workbook" {
  source = "./modules/workbook"
  count  = var.enable_workbook ? 1 : 0

  resource_group_name        = var.monitoring_resource_group_name
  location                   = var.location
  display_name               = var.workbook_display_name
  app_service_id             = local.primary_app_service_id
  log_analytics_workspace_id = local.effective_log_analytics_workspace_id
  tags                       = var.tags
}
