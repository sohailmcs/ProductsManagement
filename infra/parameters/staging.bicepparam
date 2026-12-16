
using '../staging.bicep'

param location = 'canadacentral'
param sqlLocation = 'canadaeast'

param sharedResourceGroupName = 'rg-productsmanagement-dev'
param appServicePlanName = 'asp-productsmanagement-dev'
param registryName = 'productsmanagementdev'

param webAppName = 'web-productsmanagement-staging-87958'
param sqlServerName = 'sql-productsmanagement-staging-20261215'

param databaseName = 'ProductsManagementDb'
param sqlAdministratorLogin = 'sqladminuser'
param sqlAdministratorPassword = readEnvironmentVariable('SQL_ADMIN_PASSWORD_STAGING')

// Use the same image version currently deployed to Dev.
// We will verify this tag exists in ACR before deployment.
param dockerImage = 'products-management-api:35e86ff3e45273b18dfec07fdad2511808b94e88'
