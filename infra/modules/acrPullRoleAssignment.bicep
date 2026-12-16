@description('Staging Web App name')
param webAppName string

@description('Name of the existing Azure Container Registry')
param registryName string = 'productsmanagementdev'

@description('Staging Web App system-assigned managed identity principal ID')
param webAppPrincipalId string

// Reference the existing ACR in the resource group's deployment scope.
resource containerRegistry 'Microsoft.ContainerRegistry/registries@2025-04-01' existing = {
  name: registryName
}

var acrPullRoleDefinitionId = subscriptionResourceId(
  'Microsoft.Authorization/roleDefinitions',
  '7f951dda-4ed3-4680-a7ca-43fe172d538d'
)

// Assign AcrPull only to the Staging Web App identity.
resource stagingWebAppAcrPull 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(containerRegistry.id, webAppName,acrPullRoleDefinitionId)
  scope: containerRegistry
  properties: {
    roleDefinitionId: acrPullRoleDefinitionId
    principalId: webAppPrincipalId
    principalType: 'ServicePrincipal'
  }
}

output roleAssignmentId string = stagingWebAppAcrPull.id
