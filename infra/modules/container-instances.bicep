// ============================================================================
// Container Instances Module — Azure Container Instances (ACI)
// Serverless single-container deployment demonstrating the simplest
// container hosting model on Azure.
// ============================================================================

@description('Name of the container group')
param name string

@description('Azure region')
param location string

@description('Resource tags')
param tags object

@description('Container image to deploy')
param containerImage string

// ============================================================================
// Container Group (AVM)
// ============================================================================

module containerGroup 'br/public:avm/res/container-instance/container-group:0.3.0' = {
  name: '${name}-deploy'
  params: {
    name: name
    location: location
    tags: tags
    containers: [
      {
        name: 'helloworld'
        properties: {
          image: containerImage
          ports: [
            {
              port: 80
              protocol: 'TCP'
            }
          ]
          resources: {
            requests: {
              cpu: 1
              memoryInGB: 2
            }
          }
        }
      }
    ]
    ipAddressPorts: [
      {
        port: 80
        protocol: 'TCP'
      }
    ]
    ipAddressType: 'Public'
    osType: 'Linux'
    managedIdentities: {
      systemAssigned: true
    }
  }
}

// ============================================================================
// Outputs
// ============================================================================

@description('Container group resource ID')
output resourceId string = containerGroup.outputs.resourceId

@description('Container group name')
output resourceName string = containerGroup.outputs.name

@description('System-assigned managed identity principal ID')
output principalId string = containerGroup.outputs.?systemAssignedMIPrincipalId ?? ''

@description('Container group public IP address')
output ipAddress string = containerGroup.outputs.iPv4Address
