@description('Name of the Keyvault')
param keyVaultName string

@description('location of the resource to be deployed')
param location string

@description('Tags of the Resource')
param tags object

@description('Virtual Machine Scale sets Name')
param vmname string



resource keyVault 'Microsoft.KeyVault/vaults@2021-06-01-preview' = {
  name: keyVaultName
  location: location
  tags: tags
  properties: {
    sku: {
      name: 'premium'
      family:'A'
    }
    enabledForDiskEncryption: true
    tenantId: subscription().tenantId
    enabledForDeployment:true
    enabledForTemplateDeployment:true
    enableSoftDelete: true
    softDeleteRetentionInDays: 90
    enableRbacAuthorization: true
    createMode: 'default'
    accessPolicies:[
      
    ]
    
  }
}


resource randompassword 'Microsoft.Resources/deploymentScripts@2020-10-01' =  {
  name: 'password-generate'
  location: location
  kind: 'AzurePowerShell'
  properties: {
    azPowerShellVersion: '3.0' 
    retentionInterval: 'P1D'
    scriptContent: loadTextContent('randomstring.ps1')
  }
}




resource secret 'Microsoft.KeyVault/vaults/secrets@2021-06-01-preview' = {
  name: vmname 
  parent: keyVault
  properties: {
    value: randompassword.properties.outputs.password
  }
}




output vmvalue string = randompassword.properties.outputs.password
output keyvaultId string = keyVault.id
output keyvaulturl string = keyVault.properties.vaultUri

