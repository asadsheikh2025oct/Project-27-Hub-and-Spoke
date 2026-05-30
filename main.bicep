@description('The azure region where resources will be deployed')
param location string = resourceGroup().location

// 1. Deploy hub virtual network
module hubModule './hub.bicep' = {
  name: 'deploy-hub'
  params: {
    location: location
  }
}

// 2. Deploy Central Firewall
module firewallModule './firewall.bicep' = {
  name: 'deploy-firewall'
  params: {
    firewallPipId: hubModule.outputs.firewallPipId
    firewallSubnetId: hubModule.outputs.firewalSubnetId
    location: location
  }
}

// 3. Deploy routing table for spoke 1
module routeTableSpoke01 './routeTable.bicep' = {
  name: 'deploy-rt-spoke-01'
  params: {
    firewallPrivateIp: firewallModule.outputs.firewallPrivateIp
    routeTableName: 'rt-spoke-01'
    location: location
  }
}

// 5. Deploy route table for spoke 2
module routeTableSpoke02 './routeTable.bicep' = {
  name: 'deploy-rt-spoke-02'
  params: {
    firewallPrivateIp: firewallModule.outputs.firewallPrivateIp
    routeTableName: 'rt-spoke-02'
    location: location
  }
}

// 5. Deploy spoke 1
module spoke1Module './spoke.bicep' = {
  name: 'deploy-spoke-01'
  params: {
    hubVnetId: hubModule.outputs.hubVnetId
    spokeVnetAdressSpace: '10.1.0.0/16'
    spokeVnetName: 'vnet-spoke-01'
    workloadSubnetPrefix: '10.1.1.0/24'
    location: location
    routeTableId: routeTableSpoke01.outputs.routeTableId
  }
}

// 6. Deploy spoke 2
module spoke2Module './spoke.bicep' = {
  name: 'deploy-spoke-02'
  params: {
    hubVnetId: hubModule.outputs.hubVnetId
    spokeVnetAdressSpace: '10.2.0.0/16'
    spokeVnetName: 'vnet-spoke-02'
    workloadSubnetPrefix: '10.2.1.0/24'
    location: location
    routeTableId: routeTableSpoke02.outputs.routeTableId
  }
}

// 7. Return tunnel - peering Hub to Spoke 1 (inbound traffic)
resource peerHubToSpoke1 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-11-01' = {
  name: 'vnet-hub/peer-hub-to-vnet-spoke-01'
  properties: {
    remoteVirtualNetwork: {
      id: spoke1Module.outputs.spokeVnetId
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
  }
}

// 5. Return tunnel - peering Hub to spoke 2
resource peerHubToSpoke2 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-11-01' = {
  name: 'vnet-hub/peer-hub-to-vnet-spoke-02'
  properties: {
    remoteVirtualNetwork: {
      id: spoke2Module.outputs.spokeVnetId
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
  }
}
