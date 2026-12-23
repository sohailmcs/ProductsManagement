using '../production.bicep'

// ------------------------------------------------------------
// Production environment configuration
// ------------------------------------------------------------

param location = 'canadacentral'
param sqlLocation = 'canadaeast'

param sharedResourceGroupName = 'rg-productsmanagement-dev'
param registryName = 'productsmanagementdev'

// ------------------------------------------------------------
// Production resources
// Replace placeholders after finalizing resource names.
// ------------------------------------------------------------

param appServicePlanName = 'asp-productsmanagement-production'
param webAppName = 'web-productsmanagement-production-87958'
param sqlServerName = 'sql-productsmanagement-production-20261223'

// ------------------------------------------------------------
// App Service Plan sizing
// Final SKU and capacity are intentionally undecided.
// ------------------------------------------------------------

param appServicePlanSkuName = 'B1'
param appServicePlanSkuTier = 'Basic'
param appServicePlanCapacity = 1

// ------------------------------------------------------------
// SQL Database configuration
// Final SKU and capacity are intentionally undecided.
// ------------------------------------------------------------

param databaseSkuName = 'Basic'
param databaseSkuTier = 'Basic'
param databaseCapacity = 5
param databaseMaxSizeBytes = 2147483648

// ------------------------------------------------------------
// SQL administrator credentials
// Password is read from an environment variable.
// Never store the actual password in this file.
// ------------------------------------------------------------

param sqlAdministratorLogin = 'sqladminuser'
param sqlAdministratorPassword = readEnvironmentVariable('SQL_ADMIN_PASSWORD_PRODUCTION')

// ------------------------------------------------------------
// Microsoft Entra SQL administrator
// Supply the real security group details later.
// ------------------------------------------------------------

param sqlEntraAdminGroupName = 'ProductsManagement-Production-SQL-Admins'
param sqlEntraAdminGroupObjectId = '327c693a-fc53-4d6b-bd8f-3cbb26d4aafc'

// ------------------------------------------------------------
// Container image
// Must be the exact immutable image SHA tested in Staging.
// ------------------------------------------------------------

param dockerImage = 'products-management-api:6684d105dc2825d68f2493f78921431f60c034a7'
