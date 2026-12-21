targetScope = 'resourceGroup'

param alertName string
param description string
@allowed([
  0
  1
  2
  3
  4
])
param severity int
param targetResourceId string
param targetResourceRegion string
param targetResourceType string
param metricNamespace string
param metricName string
@allowed([
  'Equals'
  'GreaterThan'
  'GreaterThanOrEqual'
  'LessThan'
  'LessThanOrEqual'
])
param operator string
param threshold int
@allowed([
  'Average'
  'Count'
  'Maximum'
  'Minimum'
  'Total'
])
param timeAggregation string
param evaluationFrequency string
param windowSize string
param actionGroupId string

resource metricAlert 'Microsoft.Insights/metricAlerts@2018-03-01' = {
  name: alertName
  location: 'global'
  properties: {
    description: description
    severity: severity
    enabled: true
    scopes: [
      targetResourceId
    ]
    evaluationFrequency: evaluationFrequency
    windowSize: windowSize
    targetResourceRegion: targetResourceRegion
    targetResourceType: targetResourceType
    autoMitigate: true
    actions: [
      {
        actionGroupId: actionGroupId
      }
    ]
    criteria: {
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
      allOf: [
        {
          name: metricName
          metricNamespace: metricNamespace
          metricName: metricName
          operator: operator
          threshold: threshold
          timeAggregation: timeAggregation
          criterionType: 'StaticThresholdCriterion'
          skipMetricValidation: false
        }
      ]
    }
  }
}
