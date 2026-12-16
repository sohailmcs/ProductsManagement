targetScope = 'resourceGroup'

@description('Azure region for App Service resources')
param location string = 'canadacentral'

@description('Azure region for Azure SQL resources')
param sqlLocation string = 'canadaeast'

@description('Environment name')
param environmentName string = 'dev'

@description('Existing Azure Container Registry name')
param registryName string = 'productsmanagementdev'

@description('GitHub Actions service principal object ID')
param githubActionsPrincipalId string

@description('Full Azure Container Registry image reference, including tag')
param dockerImage string

@secure()
@description('SQL administrator password')
param sqlAdministratorPassword string

@description('SQL administrator username')
param sqlAdministratorLogin string = 'sqladminuser'

var projectName = 'productsmanagement'
var uniqueSuffix = '87958'
var sqlUniqueSuffix = '202612091431'

var appServicePlanName = 'asp-${projectName}-${environmentName}'
var webAppName = 'web-${projectName}-${environmentName}-${uniqueSuffix}'
var sqlServerName = 'sql-${projectName}-${environmentName}-${sqlUniqueSuffix}'
var databaseName = 'ProductsManagementDb'

// Azure Container Registry module
module containerRegistry './modules/containerRegistry.bicep' = {
  name: 'containerRegistryDeployment'
  params: {
    registryName: registryName
    location: location
  }
}

// App Service Plan module
module appServicePlan './modules/appServicePlan.bicep' = {
  name: 'appServicePlanDeployment'
  params: {
    location: location
    appServicePlanName: appServicePlanName
  }
}

// Web App module
module webApp './modules/webApp.bicep' = {
  name: 'webAppDeployment'
  params: {
    location: location
    appServicePlanId: appServicePlan.outputs.appServicePlanId
    webAppName: webAppName
    dockerImage: dockerImage
    registryLoginServer: containerRegistry.outputs.loginServer
    sqlServerFqdn: sqlDatabase.outputs.sqlServerFqdn
    databaseName: sqlDatabase.outputs.databaseName
    sqlAdministratorLogin: sqlAdministratorLogin
    sqlAdministratorPassword: sqlAdministratorPassword
  }
}


// ACR Role Assignments module
// Grants GitHub Actions AcrPush and Web App AcrPull.
module acrRoleAssignments './modules/acrRoleAssignments.bicep' = {
  name: 'acrRoleAssignmentsDeployment'
  params: {
    registryName: registryName
    githubActionsPrincipalId: githubActionsPrincipalId

    // Obtain Web App managed identity Object ID from webApp module output.
    webAppPrincipalId: webApp.outputs.webAppPrincipalId
  }
}


// SQL Database module
module sqlDatabase './modules/sqlDatabase.bicep' = {
  name: 'sqlDatabaseDeployment'
  params: {
    location: sqlLocation
    sqlServerName: sqlServerName
    databaseName: databaseName
    administratorLogin: sqlAdministratorLogin
    administratorPassword: sqlAdministratorPassword
  }
}

// Deployment outputs
output webAppName string = webApp.outputs.webAppName
output webAppUrl string = webApp.outputs.webAppUrl
output appServicePlanName string = appServicePlan.outputs.appServicePlanName
output sqlServerName string = sqlServerName
output databaseName string = databaseName
output appServiceLocation string = location
output sqlLocation string = sqlLocation
output sqlServerFqdn string = sqlDatabase.outputs.sqlServerFqdn
