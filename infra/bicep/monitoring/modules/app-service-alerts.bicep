targetScope = 'resourceGroup'

param location string
param appServiceName string
param appServiceId string
param actionGroupId string
param healthCheckThreshold int
param http5xxThreshold int
param averageResponseTimeThresholdSeconds int
param excessiveRequestsThreshold int

var alertPrefix = 'alert-${appServiceName}'
var metricNamespace = 'Microsoft.Web/sites'
var resourceType = 'Microsoft.Web/sites'

module healthCheck './metric-alert.bicep' = {
  name: '${appServiceName}-healthcheck-alert'
  params: {
    alertName: '${alertPrefix}-healthcheck-failed'
    description: 'App Service health check status is below 100.'
    severity: 1
    targetResourceId: appServiceId
    targetResourceRegion: location
    targetResourceType: resourceType
    metricNamespace: metricNamespace
    metricName: 'HealthCheckStatus'
    operator: 'LessThan'
    threshold: healthCheckThreshold
    timeAggregation: 'Average'
    evaluationFrequency: 'PT5M'
    windowSize: 'PT10M'
    actionGroupId: actionGroupId
  }
}

module http5xx './metric-alert.bicep' = {
  name: '${appServiceName}-http5xx-alert'
  params: {
    alertName: '${alertPrefix}-http5xx'
    description: 'App Service HTTP 5xx responses are above threshold.'
    severity: 2
    targetResourceId: appServiceId
    targetResourceRegion: location
    targetResourceType: resourceType
    metricNamespace: metricNamespace
    metricName: 'Http5xx'
    operator: 'GreaterThan'
    threshold: http5xxThreshold
    timeAggregation: 'Total'
    evaluationFrequency: 'PT5M'
    windowSize: 'PT5M'
    actionGroupId: actionGroupId
  }
}

module slowResponse './metric-alert.bicep' = {
  name: '${appServiceName}-slow-response-alert'
  params: {
    alertName: '${alertPrefix}-slow-response'
    description: 'App Service average response time is above threshold.'
    severity: 2
    targetResourceId: appServiceId
    targetResourceRegion: location
    targetResourceType: resourceType
    metricNamespace: metricNamespace
    metricName: 'AverageResponseTime'
    operator: 'GreaterThan'
    threshold: averageResponseTimeThresholdSeconds
    timeAggregation: 'Average'
    evaluationFrequency: 'PT5M'
    windowSize: 'PT10M'
    actionGroupId: actionGroupId
  }
}

module excessiveRequests './metric-alert.bicep' = {
  name: '${appServiceName}-excessive-requests-alert'
  params: {
    alertName: '${alertPrefix}-excessive-requests'
    description: 'App Service request volume is above threshold.'
    severity: 3
    targetResourceId: appServiceId
    targetResourceRegion: location
    targetResourceType: resourceType
    metricNamespace: metricNamespace
    metricName: 'Requests'
    operator: 'GreaterThan'
    threshold: excessiveRequestsThreshold
    timeAggregation: 'Total'
    evaluationFrequency: 'PT5M'
    windowSize: 'PT5M'
    actionGroupId: actionGroupId
  }
}
