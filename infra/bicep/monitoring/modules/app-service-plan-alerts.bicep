targetScope = 'resourceGroup'

param location string
param appServicePlanName string
param appServicePlanId string
param actionGroupId string
param planCpuThreshold int
param planMemoryThreshold int

var metricNamespace = 'Microsoft.Web/serverfarms'
var resourceType = 'Microsoft.Web/serverfarms'

module cpu './metric-alert.bicep' = {
  name: '${appServicePlanName}-cpu-alert'
  params: {
    alertName: 'alert-${appServicePlanName}-high-cpu'
    description: 'App Service Plan average CPU percentage is above threshold.'
    severity: 2
    targetResourceId: appServicePlanId
    targetResourceRegion: location
    targetResourceType: resourceType
    metricNamespace: metricNamespace
    metricName: 'CpuPercentage'
    operator: 'GreaterThan'
    threshold: planCpuThreshold
    timeAggregation: 'Average'
    evaluationFrequency: 'PT5M'
    windowSize: 'PT15M'
    actionGroupId: actionGroupId
  }
}

module memory './metric-alert.bicep' = {
  name: '${appServicePlanName}-memory-alert'
  params: {
    alertName: 'alert-${appServicePlanName}-high-memory'
    description: 'App Service Plan average memory percentage is above threshold.'
    severity: 2
    targetResourceId: appServicePlanId
    targetResourceRegion: location
    targetResourceType: resourceType
    metricNamespace: metricNamespace
    metricName: 'MemoryPercentage'
    operator: 'GreaterThan'
    threshold: planMemoryThreshold
    timeAggregation: 'Average'
    evaluationFrequency: 'PT5M'
    windowSize: 'PT15M'
    actionGroupId: actionGroupId
  }
}
