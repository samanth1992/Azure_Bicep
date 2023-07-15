
@description('The name of the Log Analytics workspace.')
param workspaceName string = 'myworkspace' 
@description('The location where the Log Analytics workspace will be created.')
param location string = 'East US' 

resource logAnalyticsWorkspace 'Microsoft.OperationalInsights/workspaces@2022-10-01' = {
  name: workspaceName
  location: location
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: 30
  }
}

output workspaceId string = logAnalyticsWorkspace.id
