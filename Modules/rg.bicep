targetScope = 'subscription'

@description('Location of resourcegroup to be deployed')
param location string 

@description('Name of ResourceGroup to be deployed')
param ResourceGroupName  string

@description('Tags of ResourceGroup')
param tags object

resource rg 'Microsoft.Resources/resourceGroups@2021-01-01' = {
  name: ResourceGroupName
  location: location
  tags:tags
}


output rgname string = rg.name
