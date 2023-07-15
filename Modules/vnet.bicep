param location string
param nsgid string
param vnetname string

param appsubnet string
param dmzsubnet string
param dbsubnet string
param appsubnetaddressprefix string
param dbsubnetaddressprefix string
param dmzsubnetaddressprefix string
param vnetaddressprefix string
param tags object


resource vnet 'Microsoft.Network/virtualNetworks@2021-02-01' = {
  name: vnetname
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        vnetaddressprefix
      ]
    }
    subnets: [
     {
        name: appsubnet
        properties: {
          addressPrefix: appsubnetaddressprefix
        }
     }
     {
      name: dbsubnet
      properties: {
        addressPrefix: dbsubnetaddressprefix
      }
     }
     {
      name: dmzsubnet
      properties: {
        addressPrefix: dmzsubnetaddressprefix
      }
     }
  
     ]
  }
}

resource subnet01 'Microsoft.Network/virtualNetworks/subnets@2021-02-01' = {
  name: appsubnet
  parent:vnet
  properties: {
    addressPrefix: appsubnetaddressprefix
    networkSecurityGroup: {
      id : nsgid
    }
  }
}


resource subnet02 'Microsoft.Network/virtualNetworks/subnets@2021-02-01' = {
  name: dmzsubnet
  parent:vnet
  properties: {
    addressPrefix: dmzsubnetaddressprefix
    networkSecurityGroup: {
      id : nsgid
    }
  }
}
resource subnet03 'Microsoft.Network/virtualNetworks/subnets@2021-02-01' = {
  name: dbsubnet
  parent:vnet
  properties: {
    addressPrefix: dbsubnetaddressprefix
    networkSecurityGroup: {
      id : nsgid
    }
  }
}

output vnetname string = vnet.name
output appsubnetid string = subnet01.id
output dmzsubnetid string = subnet02.id
output dbsubnetId string = subnet03.id
output appsubnetname string = subnet01.name
output dmzsubnetname string = subnet02.name
output dbsubnetname string = subnet03.name
