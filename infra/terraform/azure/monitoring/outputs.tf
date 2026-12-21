output "action_group_id" {
  description = "Action Group used by alerts."
  value       = local.effective_action_group_id
}

output "application_insights_id" {
  description = "Application Insights resource used by availability tests, if configured."
  value       = local.effective_application_insights_id
}

output "log_analytics_workspace_id" {
  description = "Log Analytics Workspace used by diagnostic settings, log alerts, Application Insights, and workbooks."
  value       = local.effective_log_analytics_workspace_id
}

output "app_service_id" {
  description = "Primary monitored App Service resource ID."
  value       = local.primary_app_service_id
}

output "app_service_ids" {
  description = "All monitored App Service resource IDs."
  value       = local.app_service_ids
}

output "existing_workbook_id" {
  description = "Existing workbook ID when a workbook is being reused instead of created."
  value       = var.existing_workbook_id
}
