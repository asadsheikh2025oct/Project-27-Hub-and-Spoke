@description('The azure region to deploy resources')
param location string = resourceGroup().location

@description('The name of the spoke virtual network')
param spokeVnetName string

@description('The address space for the spoke virtual network')
param spokeVnetAdressSpace string

@description('The address prefix for the main workload subnet inside spoke vnet')
param workloadSubnetPrefix string

@description('The resource ID of the hub virtual network to peer with')
param hubVnetId string

@description('The resource ID of route table to associate with subnets')
param routeTableId string

// 1. The Spoke Virtual Network
resource spokeVnet 'Microsoft.Network/virtualNetworks@2023-11-01' = {
  name: spokeVnetName
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [
        spokeVnetAdressSpace
      ]
    }
    subnets: [
      {
        name: 'snet-workload'
        properties: {
          addressPrefix: workloadSubnetPrefix
          routeTable: !empty(routeTableId) ? {
            id: routeTableId
          } : null
        }
      }
    ]
  }
  }

  // 2. Vnet peering spoke to hub (outbound traffic)
  resource peeringSpokeToHub 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-11-01' = {
    name: 'peer-${spokeVnetName}-to-hub'
    parent: spokeVnet
    properties: {
      remoteVirtualNetwork: {
        id: hubVnetId
      }
      allowVirtualNetworkAccess: true
      allowForwardedTraffic: true
      allowGatewayTransit: false
      useRemoteGateways: false

    }
  }

  // 3. outputs
  output spokeVnetId string = spokeVnet.id
  output spokeVnetName string = spokeVnet.name
