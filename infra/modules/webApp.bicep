@description('Azure region')
param location string

@description('Existing App Service Plan resource ID')
param appServicePlanId string

@description('Web App name')
param webAppName string

@description('Docker image')
param dockerImage string

@description('Azure Container Registry login server')
param registryLoginServer string

@description('Azure SQL Server fully qualified domain name')
param sqlServerFqdn string

@description('Azure SQL Database name')
param databaseName string

@description('SQL administrator username')
param sqlAdministratorLogin string

@secure()
@description('SQL administrator password')
param sqlAdministratorPassword string

resource webApp 'Microsoft.Web/sites@2023-12-01' = {
  name: webAppName
  location: location
  kind: 'app,linux,container'
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    serverFarmId: appServicePlanId
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'DOCKER|${registryLoginServer}/${dockerImage}'
      acrUseManagedIdentityCreds: true
      alwaysOn: true
      appSettings: [
        {
          name: 'WEBSITES_PORT'
          value: '8080'
        }
      ]
    }
  }
}

// Configure the ASP.NET Core DefaultConnection connection string
resource webAppConnectionStrings 'Microsoft.Web/sites/config@2023-12-01' = {
  parent: webApp
  name: 'connectionstrings'
  properties: {
    DefaultConnection: {
      value: 'Server=tcp:${sqlServerFqdn},1433;Initial Catalog=${databaseName};Persist Security Info=False;User ID=${sqlAdministratorLogin};Password=${sqlAdministratorPassword};MultipleActiveResultSets=False;Encrypt=True;TrustServerCertificate=False;Connection Timeout=30;'
      type: 'SQLAzure'
    }
  }
}

output webAppName string = webApp.name
output webAppUrl string = 'https://${webApp.properties.defaultHostName}'
// System-assigned managed identity Object ID.
// Used by the ACR role-assignment module to grant AcrPull.
output webAppPrincipalId string = webApp.identity.principalId
