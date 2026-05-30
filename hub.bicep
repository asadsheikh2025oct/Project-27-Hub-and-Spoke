@description('The location where the resource will be deployed.')
param location string = resourceGroup().location

@description('The name of the hub vnet')
param hubVnetName string = 'vnet-hub'

@description('The address space of hub vnet')
param hubVnetAddressSpace string = '10.0.0.0/16'

@description('The address prefix for Azure firewall subnet')
param firewallsubnetPrefix string = '10.0.1.0/24'

// 1. Public IP for Azure firewall
resource firewallPip 'Microsoft.Network/publicIPAddresses@2024-01-01' = {
    name: 'pip-hub-fw'
    location: location
    sku: {
        name: 'Standard'
    }
    properties: {
        publicIPAllocationMethod: 'Static'
    }
}

// 2. The hub Virtual Network
resource hubVnet 'Microsoft.Network/virtualNetworks@2023-09-01' = {
    name: hubVnetName
    location: location
    properties: {
        addressSpace: {
            addressPrefixes: [
                hubVnetAddressSpace
            ]
        }
        subnets: [
            {
                name: 'AzureFirewallSubnet'
                properties: {
                    addressPrefix: firewallsubnetPrefix
                }
            }
        ]
    }
}

// 3. Outputs for subsequent phases
output hubVnetId string = hubVnet.id
output hubVnetName string = hubVnet.name
output firewalSubnetId string = resourceId('Microsoft.Network/VirtualNetworks/subnets', hubVnetName, 'AzureFirewallSubnet')
output firewallPipId string = firewallPip.id
