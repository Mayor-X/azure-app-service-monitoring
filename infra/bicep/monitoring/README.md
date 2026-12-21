# App Service Monitoring Baseline

This Bicep deployment automates the monitoring baseline already tested manually in the Azure Portal.

`main.bicep` is intentionally small. It orchestrates focused modules under `modules/` so each monitoring concern can evolve independently.

## Structure

```text
infra/bicep/monitoring
|-- main.bicep
|-- example.parameters.json
|-- README.md
`-- modules
    |-- action-group.bicep
    |-- application-insights.bicep
    |-- availability-test.bicep
    |-- app-service-alerts.bicep
    |-- app-service-plan-alerts.bicep
    |-- diagnostic-settings.bicep
    |-- log-alerts.bicep
    |-- metric-alert.bicep
    `-- workbook.bicep
```

It deploys:

- Optional email Action Group.
- Optional workspace-based Application Insights resource.
- Optional Application Insights Standard availability test and alert.
- Diagnostic settings from an existing App Service to an existing Log Analytics Workspace.
- App Service metric alerts:
  - Health check failed.
  - HTTP 5xx.
  - Slow response time.
  - Excessive requests.
- App Service Plan metric alerts:
  - High CPU.
  - High memory.
- A central Log Analytics query alert for HTTP 5xx logs.
- A shared Azure Monitor Workbook.

## Before deploying

Confirm these values from the Azure Portal:

- Test App Service name.
- App Service Plan name.
- Log Analytics Workspace resource ID.
- Application Insights decision: none, existing, or create.
- Action Group resource ID.
- Azure region, for example `uksouth`.

Copy `example.parameters.json` to `test.parameters.json` and set the deployment values.

Use an existing Action Group:

```json
"createActionGroup": {
  "value": false
},
"existingActionGroupId": {
  "value": "/subscriptions/<sub-id>/resourceGroups/<rg>/providers/Microsoft.Insights/actionGroups/<action-group-name>"
}
```

Create a new email Action Group:

```json
"createActionGroup": {
  "value": true
},
"actionGroupName": {
  "value": "ag-example-monitoring-email-test"
},
"actionGroupShortName": {
  "value": "DemoMonTest"
},
"actionGroupEmailAddress": {
  "value": "team@example.com"
}
```

Application Insights options:

```json
"applicationInsightsMode": {
  "value": "none"
}
```

Use `none` when the app does not need Application Insights yet, or when this deployment should only handle platform monitoring.

```json
"applicationInsightsMode": {
  "value": "existing"
},
"existingApplicationInsightsResourceId": {
  "value": "/subscriptions/<sub-id>/resourceGroups/<rg>/providers/Microsoft.Insights/components/<appi-name>"
}
```

Use `existing` when the app already has Application Insights.

```json
"applicationInsightsMode": {
  "value": "create"
},
"applicationInsightsName": {
  "value": "appi-myapp-prod"
},
"applicationInsightsRetentionInDays": {
  "value": 90
},
"applicationInsightsSamplingPercentage": {
  "value": 100
}
```

Use `create` when the app needs a new workspace-based Application Insights resource linked to the Log Analytics Workspace.

Important: this module creates the Application Insights resource, but it does not update App Service app settings. Updating App Service app settings through ARM/Bicep can overwrite existing settings if done carelessly. After creating App Insights, add the `APPLICATIONINSIGHTS_CONNECTION_STRING` setting using the Portal, Azure CLI, or a deployment script that merges with existing settings.

## Availability test

Availability tests check the public URL from outside the App Service. This is the best signal for "can customers reach the site?"

Enable it only when `applicationInsightsMode` is `existing` or `create`:

```json
"applicationInsightsMode": {
  "value": "existing"
},
"existingApplicationInsightsResourceId": {
  "value": "/subscriptions/<sub-id>/resourceGroups/<rg>/providers/Microsoft.Insights/components/<appi-name>"
},
"enableAvailabilityTest": {
  "value": true
},
"availabilityTestName": {
  "value": "avail-myapp-prod"
},
"availabilityTestUrl": {
  "value": "https://www.example.com/health"
},
"availabilityFailedLocationCount": {
  "value": 3
}
```

The default test locations are:

- UK South
- UK West
- North Europe
- West Europe
- East US

The alert fires when 3 or more of the 5 locations fail within the alert window.

## Validate first

```powershell
az deployment group what-if `
  --resource-group "<test-resource-group>" `
  --template-file ".\infra\bicep\monitoring\main.bicep" `
  --parameters ".\infra\bicep\monitoring\test.parameters.json"
```

## Deploy to the test app

```powershell
az deployment group create `
  --resource-group "<test-resource-group>" `
  --template-file ".\infra\bicep\monitoring\main.bicep" `
  --parameters ".\infra\bicep\monitoring\test.parameters.json"
```

## After deploying

Check:

- App Service > Monitoring > Diagnostic settings.
- App Service > Monitoring > Alerts.
- App Service Plan > Monitoring > Alerts.
- Monitor > Alerts.
- Log Analytics Workspace > Logs.

Useful KQL check:

```kusto
AppServiceHTTPLogs
| where TimeGenerated > ago(30m)
| summarize Requests=count(), Failures=countif(ScStatus >= 500) by _ResourceId
```

## Promotion to production

Do not reuse the test thresholds blindly for production. Create a separate production parameters file and tune:

- `http5xxThreshold`
- `averageResponseTimeThresholdSeconds`
- `excessiveRequestsThreshold`
- `planCpuThreshold`
- `planMemoryThreshold`

Keep App Service Plan alerts deployed once per plan, not once per app.
