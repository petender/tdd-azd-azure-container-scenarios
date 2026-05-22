// ============================================================================
// Container Registry Module — Azure Container Registry (Basic)
// Shared image store for all four container hosting platforms.
// ============================================================================

@description('Name of the container registry (alphanumeric only, 5-50 chars)')
param name string

@description('Azure region')
param location string

@description('Resource tags')
param tags object

// ============================================================================
// Azure Container Registry (AVM)
// ============================================================================

module acr 'br/public:avm/res/container-registry/registry:0.6.0' = {
  name: '${name}-deploy'
  params: {
    name: name
    location: location
    tags: tags
    acrSku: 'Basic'
    acrAdminUserEnabled: false
  }
}

// ============================================================================
// Outputs
// ============================================================================

@description('Container Registry resource ID')
output resourceId string = acr.outputs.resourceId

@description('Container Registry name')
output resourceName string = acr.outputs.name

@description('Container Registry login server (e.g., crname.azurecr.io)')
output loginServer string = acr.outputs.loginServer
