// ============================================================================
// Azure Container Scenarios — Main Orchestration Template
// Deploys a public sample container to three Azure container hosting services
// and provisions AKS for a separately deployed workload.
// ============================================================================

targetScope = 'resourceGroup'

// ============================================================================
// Parameters
// ============================================================================

@description('Azure region for all resources')
param location string = 'eastus2'

@description('Environment name used in resource naming (e.g., demo, dev)')
@minLength(1)
@maxLength(20)
param environment string

@description('Project name for tagging')
param projectName string = 'azure-container-scenarios'

@description('Public container image to deploy to ACI, Container Apps, and App Service')
param containerImage string = 'mcr.microsoft.com/azuredocs/containerapps-helloworld:latest'

// ============================================================================
// Variables
// ============================================================================

var uniqueSuffix = uniqueString(resourceGroup().id)

var tags = {
  Environment: environment
  ManagedBy: 'Bicep'
  Project: projectName
  SecurityControl: 'Ignore'
}

// Resource naming — CAF conventions from architecture assessment
var logAnalyticsName = 'log-container-scenarios-${environment}'
var appInsightsName = 'appi-container-scenarios-${environment}'
var acrName = 'crcontscen${environment}${take(uniqueSuffix, 6)}'
var containerInstanceName = 'ci-container-scenarios-${environment}'
var containerAppsEnvName = 'cae-container-scenarios-${environment}'
var containerAppName = 'ca-contscen-${environment}'
var aksClusterName = 'aks-container-scenarios-${environment}'
var appServicePlanName = 'asp-container-scenarios-${environment}'
var appServiceName = 'app-contscen-${environment}-${take(uniqueSuffix, 4)}'

// AcrPull role definition ID
var acrPullRoleDefinitionId = '7f951dda-4ed3-4680-a7ca-43fe172d538d'

// ============================================================================
// Module Deployments — Phase 1: Foundation (Monitoring + Registry)
// ============================================================================

module monitoring 'modules/monitoring.bicep' = {
  name: 'monitoring-deploy'
  params: {
    logAnalyticsName: logAnalyticsName
    appInsightsName: appInsightsName
    location: location
    tags: tags
  }
}

module containerRegistry 'modules/container-registry.bicep' = {
  name: 'acr-deploy'
  params: {
    name: acrName
    location: location
    tags: tags
  }
}

// ============================================================================
// Module Deployments — Phase 2: Compute Services
// ============================================================================

module containerInstances 'modules/container-instances.bicep' = {
  name: 'aci-deploy'
  params: {
    name: containerInstanceName
    location: location
    tags: tags
    containerImage: containerImage
  }
}

module containerApps 'modules/container-apps.bicep' = {
  name: 'container-apps-deploy'
  params: {
    environmentName: containerAppsEnvName
    containerAppName: containerAppName
    location: location
    tags: tags
    containerImage: containerImage
    logAnalyticsWorkspaceId: monitoring.outputs.logAnalyticsResourceId
  }
}

module kubernetes 'modules/kubernetes.bicep' = {
  name: 'aks-deploy'
  params: {
    name: aksClusterName
    location: location
    tags: tags
    logAnalyticsWorkspaceId: monitoring.outputs.logAnalyticsResourceId
    dnsPrefix: 'aks-contscen-${environment}'
  }
}

module appService 'modules/app-service.bicep' = {
  name: 'app-service-deploy'
  params: {
    planName: appServicePlanName
    appName: appServiceName
    location: location
    tags: tags
    containerImage: containerImage
    appInsightsConnectionString: monitoring.outputs.appInsightsConnectionString
  }
}

// ============================================================================
// Role Assignments — AcrPull for compute services
// Uses variable-based naming for deterministic deployment (BCP120 compliance)
// ============================================================================

resource acr 'Microsoft.ContainerRegistry/registries@2023-07-01' existing = {
  name: acrName
}

resource acrPullForAci 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(resourceGroup().id, containerInstanceName, acrPullRoleDefinitionId)
  scope: acr
  properties: {
    roleDefinitionId: subscriptionResourceId(
      'Microsoft.Authorization/roleDefinitions',
      acrPullRoleDefinitionId
    )
    principalId: containerInstances.outputs.principalId
    principalType: 'ServicePrincipal'
  }
  dependsOn: [
    containerRegistry
  ]
}

resource acrPullForContainerApp 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(resourceGroup().id, containerAppName, acrPullRoleDefinitionId)
  scope: acr
  properties: {
    roleDefinitionId: subscriptionResourceId(
      'Microsoft.Authorization/roleDefinitions',
      acrPullRoleDefinitionId
    )
    principalId: containerApps.outputs.principalId
    principalType: 'ServicePrincipal'
  }
  dependsOn: [
    containerRegistry
  ]
}

resource acrPullForAppService 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(resourceGroup().id, appServiceName, acrPullRoleDefinitionId)
  scope: acr
  properties: {
    roleDefinitionId: subscriptionResourceId(
      'Microsoft.Authorization/roleDefinitions',
      acrPullRoleDefinitionId
    )
    principalId: appService.outputs.principalId
    principalType: 'ServicePrincipal'
  }
  dependsOn: [
    containerRegistry
  ]
}

// The workloads use a public image. Private registry pulls need additional
// per-service registry configuration and an AcrPull grant for the AKS kubelet.

// ============================================================================
// Outputs
// ============================================================================

@description('ACR login server URL')
output acrLoginServer string = containerRegistry.outputs.loginServer

@description('ACR name (for az acr import)')
output acrName string = containerRegistry.outputs.resourceName

@description('ACI public IP address')
output aciEndpoint string = containerInstances.outputs.ipAddress

@description('Container App FQDN')
output containerAppFqdn string = containerApps.outputs.fqdn

@description('AKS cluster name (use kubectl for access)')
output aksClusterName string = kubernetes.outputs.resourceName

@description('App Service default hostname')
output appServiceUrl string = 'https://${appService.outputs.defaultHostname}'

@description('Log Analytics workspace name')
output logAnalyticsWorkspaceName string = monitoring.outputs.logAnalyticsName

@description('Application Insights name')
output appInsightsName string = monitoring.outputs.appInsightsName
