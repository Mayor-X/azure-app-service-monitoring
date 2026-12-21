output "web_test_id" {
  value = azurerm_application_insights_standard_web_test.this.id
}

output "availability_alert_id" {
  value = azurerm_monitor_metric_alert.availability.id
}
