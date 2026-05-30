@description('The azure region where resources will be deployed')
param location string = resourceGroup().location

@description('The resource ID of AzureFirewallSubnet inside the Hub Vnet')
param firewallSubnetId string

@description('The resource ID of the public IP address assigned to firewall')
param firewallPipId string

@description('The name of the firewall')
param firewallName string = 'fw-hub-central'

// 1. Azure Firewall Policy 
resource firewallPolicy 'Microsoft.Network/firewallPolicies@2023-11-01' = {
  name: '${firewallName}-policy'
  location: location
  properties: {
    sku: {
      tier: 'Standard'
    }
  }
}

// 2. Azure Firewall Resource
resource firewall 'Microsoft.Network/azureFirewalls@2023-11-01' = {
  name: firewallName
  location: location
  properties: {
    sku: {
      name: 'AZFW_VNet'
      tier: 'Standard'
    }
    firewallPolicy: {
      id: firewallPolicy.id
    }
    ipConfigurations: [
      {
        name: 'fw-ip-config'
        properties: {
          subnet: {
            id: firewallSubnetId
          }
          publicIPAddress: {
            id: firewallPipId
          }
        }
      }
    ]
  }
}


// Outputs
output firewallPrivateIp string = firewall.properties.ipConfigurations[0].properties.privateIPAddress
