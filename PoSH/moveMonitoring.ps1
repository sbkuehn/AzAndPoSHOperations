<#
.SYNOPSIS
  Moves Windows VMs from the retired Log Analytics agent to the Azure Monitor Agent.

.DESCRIPTION
  The Log Analytics agent (MicrosoftMonitoringAgent) was retired on August 31, 2024.
  The Azure Monitor Agent doesn't take a workspace ID or key. A data collection rule decides
  what gets collected plus which workspace receives the data, so create that rule first.

  For each running Windows VM, this script:
    1. Installs the Azure Monitor Agent
    2. Associates the VM with your data collection rule
    3. Removes the Log Analytics agent, the Dependency agent, and the old guest health extension

  Good to know:
    - Each VM needs a managed identity. VMs without one are skipped with a warning.
    - Removing the Dependency agent turns off the VM insights Map for that VM. Microsoft retires both
      on June 30, 2028. The guest health preview ended on November 30, 2022.
    - VMs that already have other data collection rules keep them.
    - Add -WhatIf to see which VMs would change without touching anything.

.PARAMETER DataCollectionRuleId
  The full resource ID of the data collection rule.

.EXAMPLE
  .\moveMonitoring.ps1 -DataCollectionRuleId "/subscriptions/<sub>/resourceGroups/<rg>/providers/Microsoft.Insights/dataCollectionRules/<rule>" -WhatIf

.LINK
  https://learn.microsoft.com/azure/azure-monitor/agents/azure-monitor-agent-migration
#>

[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory = $true)]
    [string] $DataCollectionRuleId
)

$ErrorActionPreference = 'Stop'
$retiredExtensions = "MicrosoftMonitoringAgent", "DependencyAgentWindows", "GuestHealthWindowsAgent"
$associationName = "$(($DataCollectionRuleId -split '/')[-1])-association"

# Extensions can only be changed on running VMs
$vms = Get-AzVM -Status | Where-Object {
    $_.StorageProfile.OsDisk.OsType -eq "Windows" -and $_.PowerState -eq "VM running"
}

ForEach($vm in $vms){
    if (-not $vm.Identity) {
        Write-Warning "$($vm.Name) has no managed identity. Turn one on, then run this again."
        continue
    }

    if (-not $PSCmdlet.ShouldProcess($vm.Name, "Move to the Azure Monitor Agent")) { continue }

    try {
        # Install the new agent and connect it to the rule before removing anything
        Set-AzVMExtension -ExtensionName "AzureMonitorWindowsAgent" -ResourceGroupName $vm.ResourceGroupName -VMName $vm.Name `
            -Publisher "Microsoft.Azure.Monitor" `
            -ExtensionType "AzureMonitorWindowsAgent" `
            -TypeHandlerVersion 1.0 `
            -EnableAutomaticUpgrade $true `
            -Location $vm.Location | Out-Null

        New-AzDataCollectionRuleAssociation -AssociationName $associationName -ResourceUri $vm.Id `
            -DataCollectionRuleId $DataCollectionRuleId | Out-Null

        # Match on type, since the extension's name can differ from VM to VM
        Get-AzVMExtension -ResourceGroupName $vm.ResourceGroupName -VMName $vm.Name |
            Where-Object { $_.ExtensionType -in $retiredExtensions } |
            ForEach-Object {
                Remove-AzVMExtension -ResourceGroupName $vm.ResourceGroupName -VMName $vm.Name -Name $_.Name -Force | Out-Null
            }

        Write-Output "$($vm.Name) moved to the Azure Monitor Agent."
    }
    catch {
        Write-Warning "$($vm.Name) didn't finish: $($_.Exception.Message)"
    }
}
