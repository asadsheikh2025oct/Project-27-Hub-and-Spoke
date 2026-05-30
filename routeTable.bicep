@description('The azure region where resources will be deployed')
param location string = resourceGroup().location

@description('The name of the route table')
param routeTableName string

@description('The private IP address of the firewall inside hub vnet')
param firewallPrivateIp string

// 1. route table
resource routeTable 'Microsoft.Network/routeTables@2023-11-01' = {
  name: routeTableName
  location: location
  properties: {
    disableBgpRoutePropagation: false
    routes: [
      {
        name: 'rw-force-all-to-firewall'
        properties: {
          addressPrefix: '0.0.0.0/0'
          nextHopType: 'VirtualAppliance'
          nextHopIpAddress: firewallPrivateIp
        }
      }
    ]
  }
}

// 2. outputs
output routeTableId string = routeTable.id
