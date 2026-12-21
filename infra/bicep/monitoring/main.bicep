targetScope = 'resourceGroup'

@description('Azure region for regional monitoring resources, for example ukwest or uksouth.')
param location string = resourceGroup().location

@description('Existing App Service name to monitor.')
param appServiceName string

@description('Existing App Service Plan name used by the App Service.')
param appServicePlanName string

@description('Existing Log Analytics Workspace resource ID.')
param logAnalyticsWorkspaceId string

@description('Application Insights mode: none, existing, or create.')
@allowed([
  'none'
  'existing'
  'create'
])
param applicationInsightsMode string = 'none'

@description('Application Insights resource name. Required when applicationInsightsMode is create.')
param applicationInsightsName string = ''

@description('Existing Application Insights resource ID. Required when applicationInsightsMode is existing.')
param existingApplicationInsightsResourceId string = ''

@description('Application Insights retention in days when creating a new resource.')
param applicationInsightsRetentionInDays int = 90

@description('Application Insights sampling percentage when creating a new resource.')
@minValue(0)
@maxValue(100)
param applicationInsightsSamplingPercentage int = 100

@description('Create a new email Action Group. Set to false if you want to use an existing Action Group ID.')
param createActionGroup bool = false

@description('Existing Azure Monitor Action Group resource ID. Required when createActionGroup is false.')
param existingActionGroupId string = ''

@description('Action Group name to create when createActionGroup is true.')
param actionGroupName string = 'ag-example-monitoring-email'

@description('Short display name for the Action Group. Azure requires this to be 12 characters or fewer.')
@maxLength(12)
param actionGroupShortName string = 'DemoMon'

@description('Email address that should receive alert notifications when createActionGroup is true.')
param actionGroupEmailAddress string = ''

@description('Enable App Service diagnostic settings to Log Analytics.')
param enableDiagnosticSettings bool = true

@description('Enable App Service metric alerts.')
param enableAppServiceAlerts bool = true

@description('Enable App Service Plan metric alerts.')
param enablePlanAlerts bool = true

@description('Enable centralized Log Analytics query alerts.')
param enableLogAlerts bool = true

@description('Enable the shared Azure Monitor Workbook.')
param enableWorkbook bool = true

@description('Enable Application Insights Standard availability test. Requires applicationInsightsMode to be existing or create.')
param enableAvailabilityTest bool = false

@description('Availability test name. Required when enableAvailabilityTest is true.')
param availabilityTestName string = 'avail-${appServiceName}'

@description('Public URL checked by the availability test. Use the custom domain or health endpoint, for example https://example.com/health.')
param availabilityTestUrl string = ''

@description('How often the availability test runs, in seconds. 300 means every 5 minutes.')
param availabilityTestFrequencyInSeconds int = 300

@description('Availability test timeout, in seconds.')
param availabilityTestTimeoutInSeconds int = 120

@description('Number of failed locations required before the availability alert fires.')
param availabilityFailedLocationCount int = 3

@description('Availability test locations. Microsoft recommends at least five locations.')
param availabilityTestLocations array = [
  'emea-ru-msa-edge'
  'emea-se-sto-edge'
  'emea-gb-db3-azr'
  'emea-nl-ams-azr'
  'us-va-ash-azr'
]

@description('Alert threshold: App Service health check status below this value is unhealthy.')
param healthCheckThreshold int = 100

@description('Alert threshold: total HTTP 5xx responses in the alert window.')
param http5xxThreshold int = 5

@description('Alert threshold: average response time in seconds.')
param averageResponseTimeThresholdSeconds int = 3

@description('Alert threshold: total requests in the alert window. Tune this after observing normal traffic.')
param excessiveRequestsThreshold int = 100

@description('Alert threshold: App Service Plan average CPU percentage.')
param planCpuThreshold int = 80

@description('Alert threshold: App Service Plan average memory percentage.')
param planMemoryThreshold int = 80

@description('Workbook display name.')
param workbookDisplayName string = 'App Service Monitoring'

@description('Tags to apply to resources created by this deployment.')
param tags object = {
  workload: 'monitoring'
  managedBy: 'bicep'
}

resource appService 'Microsoft.Web/sites@2023-12-01' existing = {
  name: appServiceName
}

resource appServicePlan 'Microsoft.Web/serverfarms@2023-12-01' existing = {
  name: appServicePlanName
}

module actionGroup './modules/action-group.bicep' = if (createActionGroup) {
  name: 'action-group-${actionGroupName}'
  params: {
    actionGroupName: actionGroupName
    shortName: actionGroupShortName
    emailAddress: actionGroupEmailAddress
    tags: tags
  }
}

var actionGroupId = createActionGroup ? resourceId('Microsoft.Insights/actionGroups', actionGroupName) : existingActionGroupId
var applicationInsightsResourceId = applicationInsightsMode == 'create' ? resourceId('Microsoft.Insights/components', applicationInsightsName) : (applicationInsightsMode == 'existing' ? existingApplicationInsightsResourceId : '')

module applicationInsights './modules/application-insights.bicep' = if (applicationInsightsMode == 'create') {
  name: 'app-insights-${applicationInsightsName}'
  params: {
    location: location
    applicationInsightsName: applicationInsightsName
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
    retentionInDays: applicationInsightsRetentionInDays
    samplingPercentage: applicationInsightsSamplingPercentage
    tags: tags
  }
}

module diagnostics './modules/diagnostic-settings.bicep' = if (enableDiagnosticSettings) {
  name: 'diagnostics-${appServiceName}'
  params: {
    appServiceName: appServiceName
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
  }
}

module appServiceAlerts './modules/app-service-alerts.bicep' = if (enableAppServiceAlerts) {
  name: 'app-alerts-${appServiceName}'
  dependsOn: [
    actionGroup
  ]
  params: {
    location: location
    appServiceName: appServiceName
    appServiceId: appService.id
    actionGroupId: actionGroupId
    healthCheckThreshold: healthCheckThreshold
    http5xxThreshold: http5xxThreshold
    averageResponseTimeThresholdSeconds: averageResponseTimeThresholdSeconds
    excessiveRequestsThreshold: excessiveRequestsThreshold
  }
}

module planAlerts './modules/app-service-plan-alerts.bicep' = if (enablePlanAlerts) {
  name: 'plan-alerts-${appServicePlanName}'
  dependsOn: [
    actionGroup
  ]
  params: {
    location: location
    appServicePlanName: appServicePlanName
    appServicePlanId: appServicePlan.id
    actionGroupId: actionGroupId
    planCpuThreshold: planCpuThreshold
    planMemoryThreshold: planMemoryThreshold
  }
}

module logAlerts './modules/log-alerts.bicep' = if (enableLogAlerts) {
  name: 'log-alerts-${appServiceName}'
  dependsOn: [
    actionGroup
  ]
  params: {
    location: location
    appServiceName: appServiceName
    appServiceId: appService.id
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
    actionGroupId: actionGroupId
    http5xxThreshold: http5xxThreshold
  }
}

module availabilityTest './modules/availability-test.bicep' = if (enableAvailabilityTest && applicationInsightsMode != 'none') {
  name: 'availability-${availabilityTestName}'
  dependsOn: [
    applicationInsights
    actionGroup
  ]
  params: {
    location: location
    availabilityTestName: availabilityTestName
    requestUrl: availabilityTestUrl
    applicationInsightsResourceId: applicationInsightsResourceId
    actionGroupId: actionGroupId
    frequencyInSeconds: availabilityTestFrequencyInSeconds
    timeoutInSeconds: availabilityTestTimeoutInSeconds
    failedLocationCount: availabilityFailedLocationCount
    testLocations: availabilityTestLocations
    tags: tags
  }
}

module workbook './modules/workbook.bicep' = if (enableWorkbook) {
  name: 'workbook-${appServiceName}'
  params: {
    location: location
    workbookName: guid(resourceGroup().id, appServiceName, 'monitoring-workbook')
    workbookDisplayName: workbookDisplayName
    appServiceId: appService.id
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
    tags: tags
  }
}

output effectiveActionGroupId string = actionGroupId
output effectiveApplicationInsightsResourceId string = applicationInsightsResourceId
