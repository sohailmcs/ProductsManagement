using '../main.bicep'

param sqlAdministratorLogin = 'sqladminuser'

param sqlAdministratorPassword = readEnvironmentVariable('SQL_ADMIN_PASSWORD')
param githubActionsPrincipalId = 'd6e9f540-f9e4-46a6-88d3-4370f02e3ff2'
param dockerImage = 'products-management-api:cf0f57d58f101cd29f6fcee162dbd0526e96e8f7'
