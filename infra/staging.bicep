
targetScope = 'resourceGroup'

@description('Azure region for the Staging Web App')
param location string = 'canadacentral'

@description('Azure region for the Staging SQL Server')
param sqlLocation string = 'canadaeast'

@description('Resource group containing shared Dev infrastructure')
param sharedResourceGroupName string = 'rg-productsmanagement-dev'

@description('Existing shared App Service Plan name')
param appServicePlanName string = 'asp-productsmanagement-dev'

@description('Existing shared Azure Container Registry name')
param registryName string = 'productsmanagementdev'

@description('Staging Web App name')
param webAppName string

@description('Globally unique Staging SQL Server name')
param sqlServerName string

@description('Docker image including its SHA tag')
param dockerImage string

@description('SQL database name')
param databaseName string = 'ProductsManagementDb'

@secure()
@description('Staging SQL administrator password')
param sqlAdministratorPassword string

@description('SQL administrator username')
param sqlAdministratorLogin string = 'sqladminuser'

// Reference the existing App Service Plan in the Dev resource group.
// This does not create or modify the plan.
resource sharedAppServicePlan 'Microsoft.Web/serverfarms@2023-12-01' existing = {
  name: appServicePlanName
  scope: resourceGroup(sharedResourceGroupName)
}

// Reference the existing ACR in the Dev resource group.
// This does not create another registry.
resource sharedContainerRegistry 'Microsoft.ContainerRegistry/registries@2025-04-01' existing = {
  name: registryName
  scope: resourceGroup(sharedResourceGroupName)
}

// Create the Staging SQL Server and database.
module sqlDatabase  './modules/sqlDatabase.bicep' = {
  name: 'stagingSqlDatabaseDeployment'
  params: {
    location: sqlLocation
    sqlServerName: sqlServerName
    databaseName: databaseName
    administratorLogin: sqlAdministratorLogin
    administratorPassword: sqlAdministratorPassword
  }
}

// Allow connections from Azure services to the Staging SQL Server.
resource stagingSqlServer 'Microsoft.Sql/servers@2023-08-01' existing = {
  name: sqlServerName
}

resource stagingSqlAzureServicesFirewallRule 'Microsoft.Sql/servers/firewallRules@2023-08-01' = {
  parent: stagingSqlServer
  name: 'AllowAzureServices'
  properties: {
    startIpAddress: '0.0.0.0'
    endIpAddress: '0.0.0.0'
  }
  dependsOn: [
    sqlDatabase
  ]
}


// Create the Staging Web App using the shared App Service Plan.
module webApp './modules/webApp.bicep' = {
  name: 'stagingWebAppDeployment'
  params: {
    location: location
    appServicePlanId: sharedAppServicePlan.id
    webAppName: webAppName
    dockerImage: dockerImage
    registryLoginServer: sharedContainerRegistry.properties.loginServer
    sqlServerFqdn: sqlDatabase.outputs.sqlServerFqdn
    databaseName: databaseName
    sqlAdministratorLogin: sqlAdministratorLogin
    sqlAdministratorPassword: sqlAdministratorPassword
  }
}

// Grant AcrPull to the Staging Web App identity.
// This module is deployed into the Dev resource group,
// where the shared ACR actually exists.
module stagingAcrPermissions './modules/acrPullRoleAssignment.bicep' = {
  name: 'stagingAcrPullDeployment'
  scope: resourceGroup(sharedResourceGroupName)
  params: {
    webAppName: webAppName
    registryName: registryName
    webAppPrincipalId: webApp.outputs.webAppPrincipalId
  }
}

// Deployment outputs
output stagingWebAppName string = webApp.outputs.webAppName
output stagingWebAppUrl string = webApp.outputs.webAppUrl
output stagingSqlServerName string = sqlDatabase.outputs.sqlServerName
output stagingDatabaseName string = sqlDatabase.outputs.databaseName
output stagingSqlServerFqdn string = sqlDatabase.outputs.sqlServerFqdn
output sharedAppServicePlanId string = sharedAppServicePlan.id
output sharedRegistryLoginServer string = sharedContainerRegistry.properties.loginServer
