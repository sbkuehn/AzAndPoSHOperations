<#
.SYNOPSIS
    Removes an extension from a single Azure VM.

.DESCRIPTION
    Removes the named extension from one VM. The VM itself is not changed otherwise.

.PARAMETER rg
    The resource group that holds the VM.

.PARAMETER vmName
    The name of the VM.

.PARAMETER extName
    The name of the extension to remove.

.EXAMPLE
    .\removeVmExt.ps1 -rg "rg-demo" -vmName "vm-demo-01" -extName "DependencyAgentWindows"

.NOTES
    Author: Shannon Eldridge-Kuehn
    Date:   2021-11-05
    Requirements:
        - Az PowerShell module
        - Virtual Machine Contributor or higher
#>

<#
© 2021 Microsoft Corporation. 
All rights reserved. Sample scripts/code provided herein are not supported under any Microsoft standard support program 
or service. The sample scripts/code are provided AS IS without warranty of any kind. Microsoft disclaims all implied 
warranties including, without limitation, any implied warranties of merchantability or of fitness for a particular purpose. 
The entire risk arising out of the use or performance of the sample scripts and documentation remains with you. In no event 
shall Microsoft, its authors, or anyone else involved in the creation, production, or delivery of the scripts be liable for 
any damages whatsoever (including, without limitation, damages for loss of business profits, business interruption, loss of 
business information, or other pecuniary loss) arising out of the use of or inability to use the sample scripts or 
documentation, even if Microsoft has been advised of the possibility of such damages.
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$rg,
    [Parameter(Mandatory=$true)]
    [string]$vmName,
    [Parameter(Mandatory=$true)]
    [string]$extName
)

Remove-AzVMExtension -ResourceGroupName $rg -VMName $vmName -Name $extName
