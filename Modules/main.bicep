
param location string

param resourceGroupName string
param appsubnet string
param appsubnetaddressprefix string
param dbsubnet string
param dbsubnetaddressprefix string
param dmzsubnet string
param dmzsubnetaddressprefix string
param nsgid string
param vnetaddressprefix string
param vnetname string
param keyVaultName string
param vmname string
param workspacename string

param tags object

module resourceGroup 'rg.bicep' = {
  scope:subscription()
  name:'RGdeployment-${deployment().name}'
  params:{
     location: location
     ResourceGroupName: resourceGroupName
     tags: tags
  }   
}

module vnet 'vnet.bicep' = {
  name: 'vnetdeployment-${deployment().name}'
  params:{
     appsubnet:appsubnet
     appsubnetaddressprefix:appsubnetaddressprefix
     dbsubnet:dbsubnet
     dbsubnetaddressprefix:dbsubnetaddressprefix
     dmzsubnet:dmzsubnet
     dmzsubnetaddressprefix:dmzsubnetaddressprefix
     location:location
     nsgid:nsgid
     tags:tags
     vnetaddressprefix:vnetaddressprefix
     vnetname:vnetname
  }

}


module keyvault 'keyvault.bicep'={
name: 'keyvault-${deployment().name}'
params:{
  keyVaultName:keyVaultName
  location:location
  tags:tags 
  vmname:vmname
}
}

module loganalytics 'loganalytics.bicep'= {
name:'Loganalytics-${deployment().name}'
 params:{
 location:location
 workspaceName:workspacename
 }
}
module vm01deployment 'vm.bicep'={
name: 'vm-${deployment().name}'
params:{
 adminPassword:keyvault.outputs.vmvalue
 logAnalyticsWorkspaceid: loganalytics.outputs.workspaceId
 subnetId:vnet.outputs.appsubnetid
 adminUsername:'testadmin'
 location:location
 vmName:'VM01'
 vmSize:'D2sv2'
}
dependsOn:[
  resourceGroup
  vnet
  keyvault
  loganalytics
]
}


module vm02deployment 'vm.bicep'={
  name: 'vm-${deployment().name}'
  params:{
   adminPassword:keyvault.outputs.vmvalue
   logAnalyticsWorkspaceid: loganalytics.outputs.workspaceId
   subnetId:vnet.outputs.appsubnetid
   adminUsername:'testadmin'
   location:location
   vmName:'VM02'
   vmSize:'D2sv2'
  }
  dependsOn:[
    resourceGroup
    vnet
    keyvault
    loganalytics
  ]
  }

module dbvmdeployment 'vm.bicep'={
  name: 'dbvm-${deployment().name}'
  params:{
   adminPassword:keyvault.outputs.vmvalue
   logAnalyticsWorkspaceid: loganalytics.outputs.workspaceId
   subnetId:vnet.outputs.dbsubnetId
   adminUsername:'dbadmin'
   location:location
   vmName:'DBVM01'
   vmSize:'D2sv2'
  }
  dependsOn:[
    resourceGroup
    vnet
    keyvault
    loganalytics
  ]
  }
module storage 'storage.bicep' = {
  name: 'storage-${deployment().name}'
  params:{
    location:location
    skuName: 'Standard_LRS'
    storageAccountName:''
  }
}


module apgdeployment 'apg.bicep' ={
name: 'apgdeployment-${deployment().name}'
params:{
    location:location
    resourceGroupName:resourceGroupName
    subnetName:vnet.outputs.dmzsubnetname
    subscriptionId:subscription().id
    vm1Fqdn:vm01deployment.outputs.VmIp
    vm2Fqdn:vm02deployment.outputs.VmIp
    vnetName:vnet.outputs.vnetname
  }
}
