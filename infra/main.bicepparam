using './main.bicep'

param environment = readEnvironmentVariable('AZURE_ENV_NAME', 'demo')
param location = readEnvironmentVariable('AZURE_LOCATION', 'eastus2')
param projectName = 'azure-container-scenarios'
param containerImage = 'mcr.microsoft.com/azuredocs/containerapps-helloworld:latest'
