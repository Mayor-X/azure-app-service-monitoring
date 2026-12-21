targetScope = 'resourceGroup'

param location string
param appServiceName string
param appServiceId string
param logAnalyticsWorkspaceId string
param actionGroupId string
param http5xxThreshold int

var http5xxQuery = 'AppServiceHTTPLogs\n| where TimeGenerated > ago(5m)\n| where _ResourceId =~ "${appServiceId}"\n| where ScStatus >= 500\n| summarize FailureCount = count() by _ResourceId'

resource http5xxLogAlert 'Microsoft.Insights/scheduledQueryRules@2023-12-01' = {
  name: 'alert-${appServiceName}-central-http5xx-log'
  location: location
  kind: 'LogAlert'
  properties: {
    displayName: 'alert-${appServiceName}-central-http5xx-log'
    description: 'Central Log Analytics alert for App Service HTTP 5xx responses.'
    enabled: true
    severity: 2
    scopes: [
      logAnalyticsWorkspaceId
    ]
    evaluationFrequency: 'PT5M'
    windowSize: 'PT5M'
    actions: {
      actionGroups: [
        actionGroupId
      ]
    }
    criteria: {
      allOf: [
        {
          query: http5xxQuery
          timeAggregation: 'Total'
          metricMeasureColumn: 'FailureCount'
          operator: 'GreaterThan'
          threshold: http5xxThreshold
          failingPeriods: {
            numberOfEvaluationPeriods: 1
            minFailingPeriodsToAlert: 1
          }
        }
      ]
    }
    autoMitigate: true
  }
}
