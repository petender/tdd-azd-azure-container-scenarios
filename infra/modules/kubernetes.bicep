// ============================================================================
// Kubernetes Module — Azure Kubernetes Service (AKS)
// Free-tier cluster with single B2s node for full Kubernetes orchestration demo.
// Deploy the optional container workload separately, as described in the README.
// ============================================================================

@description('Name of the AKS cluster')
param name string

@description('Azure region')
param location string

@description('Resource tags')
param tags object

@description('Log Analytics workspace resource ID for monitoring')
param logAnalyticsWorkspaceId string

@description('DNS prefix for the AKS cluster FQDN')
param dnsPrefix string

// ============================================================================
// AKS Cluster (AVM)
// ============================================================================

module aksCluster 'br/public:avm/res/container-service/managed-cluster:0.4.0' = {
  name: '${name}-deploy'
  params: {
    name: name
    location: location
    tags: tags
    managedIdentities: {
      systemAssigned: true
    }
    primaryAgentPoolProfile: [
      {
        name: 'systempool'
        count: 1
        vmSize: 'Standard_B2s'
        mode: 'System'
        osType: 'Linux'
        type: 'VirtualMachineScaleSets'
      }
    ]
    dnsPrefix: dnsPrefix
    diagnosticSettings: [
      {
        workspaceResourceId: logAnalyticsWorkspaceId
      }
    ]
  }
}

// ============================================================================
// Outputs
// ============================================================================

@description('AKS cluster resource ID')
output resourceId string = aksCluster.outputs.resourceId

@description('AKS cluster name')
output resourceName string = aksCluster.outputs.name

@description('AKS system-assigned managed identity principal ID')
output principalId string = aksCluster.outputs.systemAssignedMIPrincipalId
