// ============================================================================
// App Service Module — App Service Plan + Web App for Containers
// PaaS web hosting for containerized applications using Linux containers.
// ============================================================================

@description('Name of the App Service Plan')
param planName string

@description('Name of the App Service (Web App)')
param appName string

@description('Azure region')
param location string

@description('Resource tags')
param tags object

@description('Container image to deploy')
param containerImage string

@description('Application Insights connection string for APM')
param appInsightsConnectionString string

// ============================================================================
// App Service Plan (AVM)
// ============================================================================

module appServicePlan 'br/public:avm/res/web/serverfarm:0.4.0' = {
  name: '${planName}-deploy'
  params: {
    name: planName
    location: location
    tags: tags
    skuName: 'B1'
    skuCapacity: 1
    kind: 'linux'
    reserved: true
  }
}

// ============================================================================
// Web App for Containers (AVM)
// ============================================================================

module webApp 'br/public:avm/res/web/site:0.12.0' = {
  name: '${appName}-deploy'
  params: {
    name: appName
    location: location
    tags: tags
    kind: 'app,linux,container'
    serverFarmResourceId: appServicePlan.outputs.resourceId
    managedIdentities: {
      systemAssigned: true
    }
    siteConfig: {
      linuxFxVersion: 'DOCKER|${containerImage}'
      alwaysOn: true
      ftpsState: 'Disabled'
      minTlsVersion: '1.2'
      http20Enabled: true
    }
    appSettingsKeyValuePairs: {
      WEBSITES_ENABLE_APP_SERVICE_STORAGE: 'false'
      APPLICATIONINSIGHTS_CONNECTION_STRING: appInsightsConnectionString
    }
  }
}

// ============================================================================
// Outputs
// ============================================================================

@description('App Service resource ID')
output resourceId string = webApp.outputs.resourceId

@description('App Service name')
output resourceName string = webApp.outputs.name

@description('System-assigned managed identity principal ID')
output principalId string = webApp.outputs.systemAssignedMIPrincipalId

@description('App Service default hostname')
output defaultHostname string = webApp.outputs.defaultHostname
