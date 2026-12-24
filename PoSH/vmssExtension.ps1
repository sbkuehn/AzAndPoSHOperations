<#
.SYNOPSIS
    Adds an extension to an Azure VM Scale Set.

.DESCRIPTION
    Gets an existing VM Scale Set, adds the chosen extension to its model, then updates the scale set.
    First written to add the Network Watcher extension.

.PARAMETER vmScaleSetResourceGroup
    The resource group that holds the VM Scale Set.

.PARAMETER extensionName
    The name to give the extension.

.PARAMETER vmScaleSetName
    The name of the VM Scale Set.

.PARAMETER publisher
    The extension publisher.

.PARAMETER type
    The extension type.

.EXAMPLE
    .\vmssExtension.ps1 -vmScaleSetResourceGroup "rg-demo" -vmScaleSetName "vmss-demo" `
                        -extensionName "NetworkWatcher" `
                        -publisher "Microsoft.Azure.NetworkWatcher" -type "NetworkWatcherAgentWindows"

.NOTES
    Author: Shannon Eldridge-Kuehn
    Date:   2019-10-25
    Requirements:
        - Az PowerShell module
        - Virtual Machine Contributor or higher
#>

<#
© 2019 Microsoft Corporation. 
All rights reserved. Sample scripts/code provided herein are not supported under any Microsoft standard support program 
or service. The sample scripts/code are provided AS IS without warranty of any kind. Microsoft disclaims all implied 
warranties including, without limitation, any implied warranties of merchantability or of fitness for a particular purpose. 
The entire risk arising out of the use or performance of the sample scripts and documentation remains with you. In no event 
shall Microsoft, its authors, or anyone else involved in the creation, production, or delivery of the scripts be liable for 
any damages whatsoever (including, without limitation, damages for loss of business profits, business interruption, loss of 
business information, or other pecuniary loss) arising out of the use of or inability to use the sample scripts or 
documentation, even if Microsoft has been advised of the possibility of such damages.
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)]
    [striong]$vmScaleSetResourceGroup,
    [Parameter(Mandatory=$true)]
    [string]$extensionName,
    [Parameter(Mandatory=$true)]
    [string]$vmScaleSetName,
    [Parameter(Mandatory=$true)]
    [string]$publisher,
    [Parameter(Mandatory=$true)]
    [string]$type
)

# Get the scale set object
$vmScaleSet = Get-AzVmss `
  -ResourceGroupName $vmScaleSetResourceGroup `
  -VMScaleSetName $vmScaleSetName

# Add the Application Health extension to the scale set model
Add-AzVmssExtension -VirtualMachineScaleSet $vmScaleSet `
  -Name $extensionName `
  -Publisher $publisher `
  -Type $type `
  -TypeHandlerVersion "1.4" `
  -AutoUpgradeMinorVersion $True
  
# Update the scale set
Update-AzVmss -ResourceGroupName $vmScaleSetResourceGroup `
  -Name $vmScaleSetName `
  -VirtualMachineScaleSet $vmScaleSet
