// ============================================================================
// Container Apps Module — Container Apps Environment + Container App
// Managed container platform with scale-to-zero and HTTP auto-scaling.
// Demonstrates the ACA serverless microservices model.
// ============================================================================

@description('Name of the Container Apps Environment')
param environmentName string

@description('Name of the Container App')
param containerAppName string

@description('Azure region')
param location string

@description('Resource tags')
param tags object

@description('Container image to deploy')
param containerImage string

@description('Log Analytics workspace resource ID for environment logging')
param logAnalyticsWorkspaceId string

// ============================================================================
// Container Apps Environment (AVM)
// ============================================================================

module managedEnvironment 'br/public:avm/res/app/managed-environment:0.8.0' = {
  name: '${environmentName}-deploy'
  params: {
    name: environmentName
    location: location
    tags: tags
    logAnalyticsWorkspaceResourceId: logAnalyticsWorkspaceId
    zoneRedundant: false
  }
}

// ============================================================================
// Container App (AVM)
// ============================================================================

module containerApp 'br/public:avm/res/app/container-app:0.11.0' = {
  name: '${containerAppName}-deploy'
  params: {
    name: containerAppName
    location: location
    tags: tags
    environmentResourceId: managedEnvironment.outputs.resourceId
    containers: [
      {
        name: 'helloworld'
        image: containerImage
        resources: {
          cpu: json('0.25')
          memory: '0.5Gi'
        }
      }
    ]
    ingressExternal: true
    ingressTargetPort: 80
    ingressTransport: 'auto'
    scaleMinReplicas: 0
    scaleMaxReplicas: 5
    scaleRules: [
      {
        name: 'http-scaling-rule'
        http: {
          metadata: {
            concurrentRequests: '10'
          }
        }
      }
    ]
    managedIdentities: {
      systemAssigned: true
    }
  }
}

// ============================================================================
// Outputs
// ============================================================================

@description('Container Apps Environment resource ID')
output environmentResourceId string = managedEnvironment.outputs.resourceId

@description('Container App resource ID')
output containerAppResourceId string = containerApp.outputs.resourceId

@description('Container App name')
output resourceName string = containerApp.outputs.name

@description('System-assigned managed identity principal ID')
output principalId string = containerApp.outputs.systemAssignedMIPrincipalId

@description('Container App FQDN')
output fqdn string = containerApp.outputs.fqdn
