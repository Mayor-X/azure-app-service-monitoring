targetScope = 'resourceGroup'

param location string
param availabilityTestName string
param requestUrl string
param applicationInsightsResourceId string
param actionGroupId string
param frequencyInSeconds int = 300
param timeoutInSeconds int = 120
param failedLocationCount int = 3
param testLocations array = [
  'emea-ru-msa-edge'
  'emea-se-sto-edge'
  'emea-gb-db3-azr'
  'emea-nl-ams-azr'
  'us-va-ash-azr'
]
param tags object = {}

var locationObjects = [for testLocation in testLocations: {
  Id: testLocation
}]

resource webTest 'Microsoft.Insights/webtests@2022-06-15' = {
  name: availabilityTestName
  location: location
  kind: 'standard'
  tags: union(tags, {
    'hidden-link:${applicationInsightsResourceId}': 'Resource'
  })
  properties: {
    SyntheticMonitorId: availabilityTestName
    Name: availabilityTestName
    Description: 'Standard availability test for ${requestUrl}'
    Enabled: true
    Frequency: frequencyInSeconds
    Timeout: timeoutInSeconds
    Kind: 'standard'
    RetryEnabled: true
    Locations: locationObjects
    Request: {
      RequestUrl: requestUrl
      HttpVerb: 'GET'
      FollowRedirects: true
      ParseDependentRequests: false
    }
    ValidationRules: {
      ExpectedHttpStatusCode: 200
      SSLCheck: true
      SSLCertRemainingLifetimeCheck: 7
    }
  }
}

resource availabilityAlert 'Microsoft.Insights/metricAlerts@2018-03-01' = {
  name: 'alert-${availabilityTestName}-availability'
  location: 'global'
  tags: union(tags, {
    'hidden-link:${applicationInsightsResourceId}': 'Resource'
    'hidden-link:${webTest.id}': 'Resource'
  })
  properties: {
    description: 'Availability test failed from ${failedLocationCount} or more locations.'
    severity: 1
    enabled: true
    scopes: [
      webTest.id
      applicationInsightsResourceId
    ]
    evaluationFrequency: 'PT1M'
    windowSize: 'PT5M'
    autoMitigate: true
    criteria: {
      'odata.type': 'Microsoft.Azure.Monitor.WebtestLocationAvailabilityCriteria'
      webTestId: webTest.id
      componentId: applicationInsightsResourceId
      failedLocationCount: failedLocationCount
    }
    actions: [
      {
        actionGroupId: actionGroupId
      }
    ]
  }
}

output availabilityTestId string = webTest.id
output availabilityAlertId string = availabilityAlert.id
