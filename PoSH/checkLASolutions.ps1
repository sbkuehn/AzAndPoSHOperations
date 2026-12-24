<#
.SYNOPSIS
Checks for solutions attached to a Log Analytics workspace.

.DESCRIPTION
This snippet lists all Microsoft.OperationsManagement/solutions resources in a given resource group. Useful for verifying whether the SecurityInsights (Sentinel) solution is still attached (or other legacy solutions).

.PARAMETER ResourceGroupName
The resource group that contains the Log Analytics workspace.

.EXAMPLE
.\checkLASolutions.ps1 -ResourceGroupName "RG-Security"

.NOTES
Author: Shannon Eldridge-Kuehn
Date:   2025-08-24
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $true)]
    [string]$ResourceGroupName
)

Get-AzResource -ResourceGroupName $ResourceGroupName | Where-Object { 
    $_.ResourceType -eq "Microsoft.OperationsManagement/solutions" 
}
