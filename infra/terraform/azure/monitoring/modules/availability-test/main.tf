resource "azurerm_application_insights_standard_web_test" "this" {
  name                    = var.name
  resource_group_name     = var.resource_group_name
  location                = var.location
  application_insights_id = var.application_insights_id
  geo_locations           = var.geo_locations
  description             = "Standard availability test for ${var.request_url}"
  enabled                 = true
  frequency               = var.frequency
  timeout                 = var.timeout
  retry_enabled           = true
  tags = merge(var.tags, {
    "hidden-link:${var.application_insights_id}" = "Resource"
  })

  request {
    url                              = var.request_url
    http_verb                        = "GET"
    follow_redirects_enabled         = true
    parse_dependent_requests_enabled = false
  }

  validation_rules {
    expected_status_code        = 200
    ssl_check_enabled           = true
    ssl_cert_remaining_lifetime = 7
  }
}

resource "azurerm_monitor_metric_alert" "availability" {
  name                = "alert-${var.name}-availability"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_application_insights_standard_web_test.this.id, var.application_insights_id]
  description         = "Availability test failed from ${var.failed_location_count} or more locations."
  severity            = 1
  enabled             = true
  auto_mitigate       = true
  frequency           = "PT1M"
  window_size         = "PT5M"
  tags = merge(var.tags, {
    "hidden-link:${var.application_insights_id}"                            = "Resource"
    "hidden-link:${azurerm_application_insights_standard_web_test.this.id}" = "Resource"
  })

  application_insights_web_test_location_availability_criteria {
    web_test_id           = azurerm_application_insights_standard_web_test.this.id
    component_id          = var.application_insights_id
    failed_location_count = var.failed_location_count
  }

  action {
    action_group_id = var.action_group_id
  }
}
