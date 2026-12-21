# App Service Monitoring Baseline - Terraform

This Terraform deployment mirrors the Bicep monitoring baseline in `infra/bicep/monitoring`.

It deploys:

- Log Analytics Workspace.
- Existing or optional email Action Group.
- Existing or optional workspace-based Application Insights resource.
- Diagnostic settings from an existing App Service to Log Analytics.
- App Service metric alerts:
  - Health check failed.
  - HTTP 5xx.
  - Slow response time.
  - Excessive requests.
- Central Log Analytics query alert for HTTP 5xx logs.
- Optional shared Azure Monitor Workbook.
  - Current config reuses the existing workbook and does not create a duplicate.

Availability testing is intentionally disabled for now. The module remains in the repo so it can be enabled later when you are ready to monitor the public customer-facing URL from outside Azure.

The App Service and monitoring resources can live in different resource groups. Use:

```hcl
monitoring_resource_group_name  = "rg-example-monitoring"
app_service_resource_group_name = "rg-example-apps"
```

Monitoring resources are created in `monitoring_resource_group_name`. App Service resource IDs use `app_service_resource_group_name` by default.

To monitor more App Services in the same application resource group, add them to `app_service_names`:

```hcl
app_service_names = [
  "example-portal-01",
  "example-store-01",
  "example-api-01"
]
```

The same Log Analytics Workspace and Action Group are reused. Terraform creates diagnostic settings, App Service metric alerts, and log query alerts for each app in the list.

For apps in other resource groups in the same subscription, keep their names in `app_service_names` and supply overrides:

```hcl
app_service_resource_group_overrides = {
  "example-api-01" = "another-application-resource-group"
}
```

Apps without an override keep using the default resource group. Module instance keys remain the app names. An override alone does not add an app to monitoring. After updating the list and overrides, run `terraform validate` and a fresh `terraform plan`, review the target IDs and changes, then apply that plan.

To create a new Action Group, use:

```hcl
create_action_group        = true
action_group_name          = "AG-example-terraform"
action_group_short_name    = "AG-example"
action_group_email_addresses = [
  "alerts@example.com",
  "support@example.com"
]
existing_action_group_id   = ""
```

Terraform creates the Action Group in `monitoring_resource_group_name` and attaches every alert to it.

## Structure

```text
infra/terraform/azure/monitoring
|-- main.tf
|-- variables.tf
|-- outputs.tf
|-- providers.tf
|-- versions.tf
|-- terraform.tfvars.example
|-- README.md
`-- modules
    |-- action-group
    |-- app-insights
    |-- log-analytics-workspace
    |-- diagnostic-settings
    |-- metric-alert
    |-- app-service-alerts
    |-- log-alerts
    |-- availability-test
    `-- workbook
```

## Setup

Copy terraform.tfvars.example to terraform.tfvars and backend.hcl.example to backend.hcl. Replace all sample values, including notification recipients. Supply an existing storage account and container with a distinct state key for each environment. Authenticate with Azure CLI and select your subscription. Run these PowerShell commands from this directory.

    $env:ARM_SUBSCRIPTION_ID = az account show --query id -o tsv
    terraform init -backend-config=backend.hcl
    terraform validate
    terraform plan

Review the app scopes, actions and thresholds before running terraform apply.

## Important notes

Terraform uses state. Decide where state will live before using this in production. For Azure DevOps, use an Azure Storage Account backend with state locking.

This module does not update App Service app settings with the Application Insights connection string. That should be done with a safe merge process so existing app settings are not overwritten.

Application Insights Standard Web Test support requires a recent AzureRM provider. This baseline pins `azurerm >= 4.45.1`, but availability testing is disabled until needed.
