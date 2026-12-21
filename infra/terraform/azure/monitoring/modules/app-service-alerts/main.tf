locals {
  alert_prefix     = "alert-${var.app_service_name}"
  metric_namespace = "Microsoft.Web/sites"
}

module "health_check" {
  source = "../metric-alert"

  resource_group_name = var.resource_group_name
  name                = "${local.alert_prefix}-healthcheck-failed"
  description         = "App Service health check status is below 100."
  severity            = 1
  target_resource_id  = var.app_service_id
  metric_namespace    = local.metric_namespace
  metric_name         = "HealthCheckStatus"
  aggregation         = "Average"
  operator            = "LessThan"
  threshold           = var.health_check_threshold
  frequency           = "PT5M"
  window_size         = "PT5M"
  action_group_id     = var.action_group_id
  tags                = var.tags
}

module "http5xx" {
  source = "../metric-alert"

  resource_group_name = var.resource_group_name
  name                = "${local.alert_prefix}-http5xx"
  description         = "App Service HTTP 5xx responses are above threshold."
  severity            = 2
  target_resource_id  = var.app_service_id
  metric_namespace    = local.metric_namespace
  metric_name         = "Http5xx"
  aggregation         = "Total"
  operator            = "GreaterThan"
  threshold           = var.http5xx_threshold
  frequency           = "PT5M"
  window_size         = "PT5M"
  action_group_id     = var.action_group_id
  tags                = var.tags
}

module "slow_response" {
  source = "../metric-alert"

  resource_group_name = var.resource_group_name
  name                = "${local.alert_prefix}-slow-response"
  description         = "App Service average response time is above threshold."
  severity            = 2
  target_resource_id  = var.app_service_id
  metric_namespace    = local.metric_namespace
  metric_name         = "HttpResponseTime"
  aggregation         = "Average"
  operator            = "GreaterThan"
  threshold           = var.average_response_time_threshold_seconds
  frequency           = "PT5M"
  window_size         = "PT5M"
  action_group_id     = var.action_group_id
  tags                = var.tags
}

module "excessive_requests" {
  source = "../metric-alert"

  resource_group_name = var.resource_group_name
  name                = "${local.alert_prefix}-excessive-requests"
  description         = "App Service request volume is above threshold."
  severity            = 3
  target_resource_id  = var.app_service_id
  metric_namespace    = local.metric_namespace
  metric_name         = "Requests"
  aggregation         = "Total"
  operator            = "GreaterThan"
  threshold           = var.excessive_requests_threshold
  frequency           = "PT5M"
  window_size         = "PT5M"
  action_group_id     = var.action_group_id
  tags                = var.tags
}
