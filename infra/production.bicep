
targetScope = 'resourceGroup'

// ------------------------------------------------------------
// Production environment configuration
// ------------------------------------------------------------
@description('Possible outbound IPv4 addresses of the Production Web App, populated after the Web App is created')
param productionWebAppOutboundIpAddresses array = []

@description('Azure region for the Production Web App and App Service Plan')
param location string = 'canadacentral'

@description('Azure region for the Production SQL Server and database')
param sqlLocation string = 'canadaeast'

@description('Resource group containing the existing shared ACR')
param sharedResourceGroupName string = 'rg-productsmanagement-dev'

@description('Name of the existing shared Azure Container Registry')
param registryName string = 'productsmanagementdev'

@description('Production App Service Plan name')
param appServicePlanName string

@description('Production Web App name')
param webAppName string

@description('Globally unique Production SQL Server name')
param sqlServerName string

@description('Container image name and immutable SHA tag already tested in Staging')
param dockerImage string

// ------------------------------------------------------------
// App Service Plan sizing
// No Production SKU is selected by this draft.
// The values will be supplied through production.bicepparam.
// ------------------------------------------------------------

@description('App Service Plan SKU name, selected after workload assessment')
param appServicePlanSkuName string

@description('App Service Plan SKU tier')
param appServicePlanSkuTier string

@minValue(1)
param appServicePlanCapacity int = 1

// ------------------------------------------------------------
// SQL configuration
// The administrator credential is for SQL server administration,
// not for the application's runtime database connection.
// ------------------------------------------------------------

@description('Production database name')
param databaseName string = 'ProductsManagementDb'

@description('Production SQL database SKU name')
param databaseSkuName string

@description('Production SQL database SKU tier')
param databaseSkuTier string

@minValue(1)
param databaseCapacity int

@description('Maximum database size in bytes')
param databaseMaxSizeBytes int = 2147483648

@description('SQL administrator login used for server administration')
param sqlAdministratorLogin string = 'sqladminuser'


@description('Microsoft Entra security group display name for Production SQL administration')
param sqlEntraAdminGroupName string

@description('Object ID of the Production SQL administrator security group')
param sqlEntraAdminGroupObjectId string


@secure()
@description('SQL administrator password supplied securely at deployment time')
param sqlAdministratorPassword string

// ------------------------------------------------------------
// Existing shared resources
// These declarations reference existing resources.
// They do not create another App Service Plan or ACR.
// ------------------------------------------------------------

resource sharedContainerRegistry 'Microsoft.ContainerRegistry/registries@2025-04-01' existing = {
  name: registryName
  scope: resourceGroup(sharedResourceGroupName)
}

// ------------------------------------------------------------
// Dedicated Production App Service Plan
// ------------------------------------------------------------

resource productionAppServicePlan 'Microsoft.Web/serverfarms@2023-12-01' = {
  name: appServicePlanName
  location: location
  kind: 'linux'
  sku: {
    name: appServicePlanSkuName
    tier: appServicePlanSkuTier
    capacity: appServicePlanCapacity
  }
  properties: {
    reserved: true
  }
}

// ------------------------------------------------------------
// Dedicated Production SQL Server and database
// ------------------------------------------------------------

resource productionSqlServer 'Microsoft.Sql/servers@2023-08-01' = {
  name: sqlServerName
  location: sqlLocation
  properties: {
    administratorLogin: sqlAdministratorLogin
    administratorLoginPassword: sqlAdministratorPassword
    version: '12.0'
    publicNetworkAccess: 'Enabled'
    minimalTlsVersion: '1.2'
  }
}

resource productionSqlWebAppFirewallRules 'Microsoft.Sql/servers/firewallRules@2023-08-01' = [for ip in productionWebAppOutboundIpAddresses: {
  parent: productionSqlServer
  name: 'AllowProductionWebApp-${replace(ip, '.', '-')}'
  properties: {
    startIpAddress: ip
    endIpAddress: ip
  }
}]


resource productionSqlEntraAdministrator 'Microsoft.Sql/servers/administrators@2022-05-01-preview' = {
  name: 'ActiveDirectory'
  parent: productionSqlServer
  properties: {
    administratorType: 'ActiveDirectory'
    login: sqlEntraAdminGroupName
    sid: sqlEntraAdminGroupObjectId
    tenantId: tenant().tenantId
  }
}

resource productionDatabase 'Microsoft.Sql/servers/databases@2023-08-01' = {
  parent: productionSqlServer
  name: databaseName
  location: sqlLocation
  sku: {
    name: databaseSkuName
    tier: databaseSkuTier
    capacity: databaseCapacity
  }
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    maxSizeBytes: databaseMaxSizeBytes
  }
}

// ------------------------------------------------------------
// Dedicated Production Web App
// Uses a system-assigned identity to pull its container image.
// No SQL administrator credentials are placed in app settings
// or application connection strings.
// ------------------------------------------------------------

resource productionWebApp 'Microsoft.Web/sites@2023-12-01' = {
  name: webAppName
  location: location
  kind: 'app,linux,container'
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    serverFarmId: productionAppServicePlan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'DOCKER|${sharedContainerRegistry.properties.loginServer}/${dockerImage}'
      acrUseManagedIdentityCreds: true
      alwaysOn: true
      appSettings: [
        {
          name: 'WEBSITES_PORT'
          value: '8080'
        }
        {
        name: 'ConnectionStrings__DefaultConnection'
        value: 'Server=tcp:${productionSqlServer.properties.fullyQualifiedDomainName},1433;Database=${databaseName};Authentication=Active Directory Managed Identity;Encrypt=True;TrustServerCertificate=False;'
        }
        {
          name: 'Database__ApplyMigrationsOnStartup'
          value: 'false'
        }
      ]
    }
  }
}

// ------------------------------------------------------------
// Grant the Production Web App identity AcrPull on the
// existing shared ACR. The role-assignment module is deployed
// into the resource group that contains the ACR.
// ------------------------------------------------------------

module productionAcrPermissions './modules/acrPullRoleAssignment.bicep' = {
  name: 'productionAcrPullDeployment'
  scope: resourceGroup(sharedResourceGroupName)
  params: {
    webAppName: webAppName
    registryName: registryName
    webAppPrincipalId: productionWebApp.identity.principalId
  }
}

// ------------------------------------------------------------
// Deployment outputs
// ------------------------------------------------------------

output productionAppServicePlanId string = productionAppServicePlan.id
output productionWebAppName string = productionWebApp.name
output productionWebAppUrl string = 'https://${productionWebApp.properties.defaultHostName}'
output productionWebAppPrincipalId string = productionWebApp.identity.principalId
output productionSqlServerName string = productionSqlServer.name
output productionSqlServerFqdn string = productionSqlServer.properties.fullyQualifiedDomainName
output productionDatabaseName string = productionDatabase.name
output sharedRegistryLoginServer string = sharedContainerRegistry.properties.loginServer
