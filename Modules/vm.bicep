param vmName string = 'myVM'
param vmSize string = 'Standard_D2s_v3'
param adminUsername string = 'adminUser'
@secure()
param adminPassword string
param location string = 'East US'
param subnetId string
param logAnalyticsWorkspaceid string





resource nic 'Microsoft.Network/networkInterfaces@2021-05-01' = {
  name: '${vmName}-nic'
  location: location
  properties: {
    ipConfigurations: [
      {
        name: 'ipconfig'
        properties: {
          subnet: {
            id: subnetId
          }
          privateIPAllocationMethod: 'Dynamic'
        }
      }
    ]
  }
}
resource vm 'Microsoft.Compute/virtualMachines@2021-03-01' = {
  name: vmName
  location: location
  properties: {
    hardwareProfile: {
      vmSize: vmSize
    }
    osProfile: {
      computerName: vmName
      adminUsername: adminUsername
      adminPassword: adminPassword
    }
    storageProfile: {
      imageReference: {
        publisher: 'Canonical'
        offer: 'UbuntuServer'
        sku: '18.04-LTS'
        version: 'latest'
      }
      osDisk: {
        name: 'osdisk'
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 30
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: nic.id
        }
      ]
    }
  }
}



resource vmExtension 'Microsoft.Compute/virtualMachines/extensions@2021-03-01' = {
  name: 'LogAnalytics'
  location: location
  parent:vm
  properties: {
    publisher: 'Microsoft.EnterpriseCloud.Monitoring'
    type: 'OmsAgentForLinux'
    typeHandlerVersion: '1.13'
    autoUpgradeMinorVersion: true
    settings: {
      workspaceId: logAnalyticsWorkspaceid
    }
    protectedSettings: {
      workspaceKey:  listKeys(logAnalyticsWorkspaceid, '2015-03-20').primarySharedKey
    }
  }
}






output vmId string = vm.id
output vmName string = vm.name
output VmIp string = nic.properties.ipConfigurations[0].properties.privateIPAddress
