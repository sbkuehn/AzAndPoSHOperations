<#
.SYNOPSIS
    Looks up Azure regions, resource providers, and API versions.

.DESCRIPTION
    A set of lookup commands to run while writing ARM or Bicep templates. They list the available regions,
    the resource providers in a region, the resource types for a provider, then the API versions for a
    resource type. The examples use East US with Microsoft.Compute virtual machines.
    Update the subscription name before running.

.EXAMPLE
    .\check-api-versions-azure-regions.ps1

.NOTES
    Author: Shannon Eldridge-Kuehn
    Date:   2021-07-28
    Requirements:
        - Az PowerShell module
#>

# Connect to Azure account
Login-AzAccount

# Set Azure context
Set-AzContext -Subscription "<subscription name or ID>"

# Lists all regions to be queried for API versions
Get-AzLocation | more

# Lists out all Resource Providers in a given region
Get-AzResourceProvider -Location eastus -ListAvailable | Format-Table ProviderNamespace

# Lists out all resource type names
(Get-AzResourceProvider -ProviderNamespace Microsoft.Compute).ResourceTypes | Format-Table ResourceTypeName

# Obtains all relevant APIs that can be used for a resource during deployment
((Get-AzResourceProvider -ProviderNamespace Microsoft.Compute).ResourceTypes | Where-Object ResourceTypeName -eq virtualmachines).ApiVersions 
