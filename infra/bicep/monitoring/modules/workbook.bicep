targetScope = 'resourceGroup'

param location string
param workbookName string
param workbookDisplayName string
param appServiceId string
param logAnalyticsWorkspaceId string
param tags object = {}

var workbookData = {
  version: 'Notebook/1.0'
  items: [
    {
      type: 1
      content: {
        json: '# ${workbookDisplayName}\n\nMonitoring workbook for the selected App Service baseline.'
      }
      name: 'title'
    }
    {
      type: 3
      content: {
        version: 'KqlItem/1.0'
        query: 'AppServiceHTTPLogs\n| where TimeGenerated > ago(24h)\n| where _ResourceId =~ "${appServiceId}"\n| summarize Requests=count(), Failures=countif(ScStatus >= 500), AvgTimeMs=avg(TimeTaken) by bin(TimeGenerated, 30m)\n| render timechart'
        size: 0
        title: 'Requests, failures, and response time'
        queryType: 0
        resourceType: 'microsoft.operationalinsights/workspaces'
      }
      name: 'requests-chart'
    }
  ]
  isLocked: false
  fallbackResourceIds: [
    logAnalyticsWorkspaceId
  ]
}

resource workbook 'Microsoft.Insights/workbooks@2023-06-01' = {
  name: workbookName
  location: location
  kind: 'shared'
  tags: tags
  properties: {
    displayName: workbookDisplayName
    category: 'workbook'
    serializedData: string(workbookData)
    sourceId: logAnalyticsWorkspaceId
    version: '1.0'
  }
}

output workbookId string = workbook.id
