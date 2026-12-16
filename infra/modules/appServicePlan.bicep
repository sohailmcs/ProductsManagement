
@description('Azure region')
param location string

@description('App Service Plan name')
param appServicePlanName string

resource appServicePlan 'Microsoft.Web/serverfarms@2023-12-01' = {
  name: appServicePlanName
  location: location
  kind: 'linux'
  sku: {
    name: 'B1'
    tier: 'Basic'
    capacity: 1
  }
  properties: {
    reserved: true
  }
}

output appServicePlanName string = appServicePlan.name
output appServicePlanId string = appServicePlan.id
