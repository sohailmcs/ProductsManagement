
/*
===============================================================================
MODULE: acrRoleAssignments.bicep
PURPOSE:
    Manage Azure Container Registry (ACR) permissions using Azure RBAC.

    We assign:
      1. AcrPush to the GitHub Actions Enterprise Application.
      2. AcrPull to the Azure Web App's system-assigned managed identity.

IMPORTANT:
    These two role assignments already exist in our Development ACR.
    We are adopting them into Bicep using their existing assignment GUIDs.
    We are NOT creating duplicate permissions.
===============================================================================
*/


// -----------------------------------------------------------------------------
// 1. INPUT PARAMETERS
// -----------------------------------------------------------------------------

// SOURCE:
//     infra/parameters/dev.bicepparam
//     Passed through infra/main.bicep.
//
// PURPOSE:
//     Identifies which ACR receives these permissions.
//
// USAGE:
//     Used to reference the existing registry and establish RBAC scope.
//
// EXAMPLE:
//     productsmanagementdev
//
@description('Name of the existing Azure Container Registry')
param registryName string


// SOURCE:
//     Microsoft Entra ID -> Enterprise applications
//     -> github-actions-productsmanagement-dev -> Overview -> Object ID
//
// PURPOSE:
//     Identifies the GitHub Actions service principal in our Entra tenant.
//
// IMPORTANT:
//     Use the Enterprise Application Object ID, NOT the Application (client) ID.
//
// USAGE:
//     Passed as principalId when granting AcrPush.
//
// CURRENT DEVELOPMENT VALUE:
//     d6e9f540-f9e4-46a6-88d3-4370f02e3ff2
//
@description('GitHub Actions Enterprise Application service principal Object ID')
param githubActionsPrincipalId string


// SOURCE:
//     Azure Portal -> App Services -> our Web App -> Identity
//     -> System assigned -> Object (principal) ID
//
// PURPOSE:
//     Identifies the Web App's system-assigned managed identity.
//
// USAGE:
//     Passed as principalId when granting AcrPull.
//
// CURRENT DEVELOPMENT VALUE:
//     e118cc8d-ee1b-4414-82cb-c21446b1849b
//
@description('Web App system-assigned managed identity principal ID')
param webAppPrincipalId string



// -----------------------------------------------------------------------------
// 2. REFERENCE THE EXISTING ACR
// -----------------------------------------------------------------------------

// 'existing' means:
//     The registry already exists. This module references it;
//     it does not create another registry.
//
// SOURCE:
//     registryName parameter passed from main.bicep.
//
// USAGE:
//     containerRegistry is used as the scope of both role assignments.
//
resource containerRegistry 'Microsoft.ContainerRegistry/registries@2023-07-01' existing = {
  name: registryName
}



// -----------------------------------------------------------------------------
// 3. AZURE BUILT-IN ROLE DEFINITION IDS
// -----------------------------------------------------------------------------

// ROLE: AcrPush
//
// PURPOSE:
//     Allows an identity to push and manage container images in ACR.
//
// SOURCE:
//     Azure built-in role definition.
//     This GUID is a Microsoft-defined role ID, not a user-generated ID.
//
// ROLE DEFINITION GUID:
//     8311e382-0749-4cb8-b61a-304f252e45ec
//
// USAGE:
//     Assigned to the GitHub Actions service principal.
//
// subscriptionResourceId() builds the complete role definition resource ID.
//
var acrPushRoleDefinitionId = subscriptionResourceId(
  'Microsoft.Authorization/roleDefinitions',
  '8311e382-0749-4cb8-b61a-304f252e45ec'
)


// ROLE: AcrPull
//
// PURPOSE:
//     Allows an identity to pull container images from ACR.
//
// SOURCE:
//     Azure built-in role definition.
//
// ROLE DEFINITION GUID:
//     7f951dda-4ed3-4680-a7ca-43fe172d538d
//
// USAGE:
//     Assigned to the Web App managed identity.
//
var acrPullRoleDefinitionId = subscriptionResourceId(
  'Microsoft.Authorization/roleDefinitions',
  '7f951dda-4ed3-4680-a7ca-43fe172d538d'
)



// -----------------------------------------------------------------------------
// 4. EXISTING ROLE ASSIGNMENT: GITHUB ACTIONS -> ACRPUSH
// -----------------------------------------------------------------------------

// PURPOSE:
//     Allows GitHub Actions to publish Docker images to our ACR.
//
// EXISTING ASSIGNMENT GUID:
//     e49af206-dd87-4f59-b646-05d05b2b9965
//
// SOURCE:
//     Retrieved using:
//       az role assignment list --scope $acrId
//
// WHY REUSE THIS GUID?
//     This role assignment already exists in Azure.
//     Reusing its exact GUID lets Bicep manage the existing assignment
//     instead of attempting to create a second assignment.
//
// name:
//     The role assignment resource's unique GUID.
//
// scope:
//     The ACR where the permission applies.
//
// principalId:
//     The GitHub Actions Enterprise Application Object ID.
//
// roleDefinitionId:
//     The Azure built-in AcrPush role.
//
resource githubActionsAcrPush 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: 'e49af206-dd87-4f59-b646-05d05b2b9965'
  scope: containerRegistry
  properties: {
    roleDefinitionId: acrPushRoleDefinitionId
    principalId: githubActionsPrincipalId
    principalType: 'ServicePrincipal'
  }
}



// -----------------------------------------------------------------------------
// 5. EXISTING ROLE ASSIGNMENT: WEB APP -> ACRPULL
// -----------------------------------------------------------------------------

// PURPOSE:
//     Allows Azure App Service to download its Docker image from ACR.
//
// EXISTING ASSIGNMENT GUID:
//     612c79bf-e2dc-4aee-9b91-93748075e53b
//
// SOURCE:
//     Retrieved using:
//       az role assignment list --scope $acrId
//
// WHY REUSE THIS GUID?
//     This assignment already exists in Azure.
//     We preserve its GUID so Bicep can manage the same assignment.
//
// principalId:
//     The Web App's system-assigned managed identity Object ID.
//
// roleDefinitionId:
//     The Azure built-in AcrPull role.
//
resource webAppAcrPull 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: '612c79bf-e2dc-4aee-9b91-93748075e53b'
  scope: containerRegistry
  properties: {
    roleDefinitionId: acrPullRoleDefinitionId
    principalId: webAppPrincipalId
    principalType: 'ServicePrincipal'
  }
}
