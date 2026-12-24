<#
.SYNOPSIS
    Resizes an existing Azure VM.

.DESCRIPTION
    Powers off the VM, changes its size, then starts the VM again.
    Plan for downtime while the script runs.

.PARAMETER resourceGroup
    The resource group that holds the VM.

.PARAMETER vmName
    The name of the VM to resize.

.PARAMETER vmSize
    The new VM size, such as Standard_D4s_v5.

.EXAMPLE
    .\resizeVm.ps1 -resourceGroup "rg-demo" -vmName "vm-demo-01" -vmSize "Standard_D4s_v5"

.NOTES
    Author: Shannon Eldridge-Kuehn
    Date:   2020-07-27
    Requirements:
        - Az PowerShell module
        - Virtual Machine Contributor or higher
#>

<#
© 2020 Microsoft Corporation. 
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
    [string]$resourceGroup,
    [Parameter(Mandatory=$true)]
    [string]$vmName,
    [Parameter(Mandatory=$true)]
    [string]$vmSize
)

Stop-AzVM -ResourceGroupName $resourceGroup -Name $vmName -Force
$vm = Get-AzVM -ResourceGroupName $resourceGroup -VMName $vmName
$vm.HardwareProfile.VmSize = $vmSize
Update-AzVM -VM $vm -ResourceGroupName $resourceGroup
Start-AzVM -ResourceGroupName $resourceGroup -Name $vmName
