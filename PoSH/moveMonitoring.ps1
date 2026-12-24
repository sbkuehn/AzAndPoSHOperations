<#
.SYNOPSIS
  Moves Windows VMs from the retired Log Analytics agent to the Azure Monitor Agent.

.DESCRIPTION
  The Log Analytics agent (MicrosoftMonitoringAgent) was retired on August 31, 2024.
  Give this script the workspace ID you want your VMs to report to. The workspace key is no longer needed.

  First it creates a data collection rule for the workspace, or reuses the one it made last time. The rule
  collects common performance counters plus System and Application events at warning level or higher.
  If your workspace collected anything else, edit the rule afterwards or pass your own.

  Then, for each running Windows VM, it:
    1. Turns on a system-assigned managed identity if the VM has no identity
    2. Installs the Azure Monitor Agent
    3. Associates the VM with the data collection rule
    4. Keeps the Dependency agent if it's there, and points it at the new agent
    5. Removes the Log Analytics agent and the old guest health extension

  Good to know:
    - Add -WhatIf to see what would change without touching anything.
    - VMs that already have other data collection rules keep them.
    - Microsoft retires the Dependency agent and the VM insights Map on June 30, 2028.
      Add -RemoveDependencyAgent when you're ready to let them go.

.PARAMETER WorkspaceId
  The Log Analytics workspace ID (the GUID on the workspace's overview page).

.PARAMETER DataCollectionRuleId
  Optional. The full resource ID of your own data collection rule, used instead of creating one.
  To keep the VM insights Map working, that rule has to include the Microsoft-ServiceMap stream.

.PARAMETER RemoveDependencyAgent
  Optional. Removes the Dependency agent instead of keeping it.

.EXAMPLE
  .\moveMonitoring.ps1 -WorkspaceId "<workspace ID>" -WhatIf

.NOTES
  Author: Shannon Eldridge-Kuehn
  Date:   2021-02-26
  Updated: 2026-12-23

.LINK
  https://learn.microsoft.com/azure/azure-monitor/agents/azure-monitor-agent-migration
#>

[CmdletBinding(SupportsShouldProcess, DefaultParameterSetName = "Workspace")]
param(
    [Parameter(Mandatory = $true, ParameterSetName = "Workspace")]
    [guid] $WorkspaceId,

    [Parameter(Mandatory = $true, ParameterSetName = "Rule")]
    [string] $DataCollectionRuleId,

    [switch] $RemoveDependencyAgent
)

$ErrorActionPreference = 'Stop'

if ($WorkspaceId) {
    $workspace = Get-AzOperationalInsightsWorkspace | Where-Object { "$($_.CustomerId)" -eq "$WorkspaceId" }
    if (-not $workspace) { throw "No workspace with ID $WorkspaceId in this subscription. Check Get-AzContext." }

    $ruleName = "dcr-windows-$($workspace.Name)"
    $rule = Get-AzDataCollectionRule -ResourceGroupName $workspace.ResourceGroupName | Where-Object { $_.Name -eq $ruleName }

    if ($rule) {
        $DataCollectionRuleId = $rule.Id
    }
    else {
        # The rule has to live in the same region as the workspace. The VMs can be anywhere.
        $ruleJson = @{
            location   = $workspace.Location
            kind       = "Windows"
            properties = @{
                dataSources  = @{
                    performanceCounters = @(@{
                        name                       = "perfCounters"
                        streams                    = @("Microsoft-Perf")
                        samplingFrequencyInSeconds = 60
                        counterSpecifiers          = @(
                            "\Processor(_Total)\% Processor Time"
                            "\Memory\Available MBytes"
                            "\Memory\% Committed Bytes In Use"
                            "\LogicalDisk(*)\% Free Space"
                            "\LogicalDisk(*)\Free Megabytes"
                            "\Network Interface(*)\Bytes Total/sec"
                        )
                    })
                    windowsEventLogs    = @(@{
                        name         = "eventLogs"
                        streams      = @("Microsoft-Event")
                        xPathQueries = @(
                            "System!*[System[(Level=1 or Level=2 or Level=3)]]"
                            "Application!*[System[(Level=1 or Level=2 or Level=3)]]"
                        )
                    })
                    extensions          = @(@{
                        name              = "dependencyAgent"
                        extensionName     = "DependencyAgent"
                        extensionSettings = @{}
                        streams           = @("Microsoft-ServiceMap")
                    })
                }
                destinations = @{
                    logAnalytics = @(@{ name = "workspace"; workspaceResourceId = $workspace.ResourceId })
                }
                dataFlows    = @(@{
                    streams      = @("Microsoft-Perf", "Microsoft-Event", "Microsoft-ServiceMap")
                    destinations = @("workspace")
                })
            }
        } | ConvertTo-Json -Depth 10

        if ($PSCmdlet.ShouldProcess($ruleName, "Create data collection rule")) {
            $rule = New-AzDataCollectionRule -Name $ruleName -ResourceGroupName $workspace.ResourceGroupName -JsonString $ruleJson
            $DataCollectionRuleId = $rule.Id
        }
    }
}

$associationName = "$(($DataCollectionRuleId -split '/')[-1])-association"
$retiredExtensions = @("MicrosoftMonitoringAgent", "GuestHealthWindowsAgent")
if ($RemoveDependencyAgent) { $retiredExtensions += "DependencyAgentWindows" }

# Extensions can only be changed on running VMs
$vms = Get-AzVM -Status | Where-Object {
    $_.StorageProfile.OsDisk.OsType -eq "Windows" -and $_.PowerState -eq "VM running"
}

ForEach($vm in $vms){
    if (-not $PSCmdlet.ShouldProcess($vm.Name, "Move to the Azure Monitor Agent")) { continue }

    try {
        # The agent signs in with a managed identity. VMs that already have one are left alone.
        if (-not $vm.Identity) {
            $target = Get-AzVM -ResourceGroupName $vm.ResourceGroupName -Name $vm.Name
            Update-AzVM -ResourceGroupName $vm.ResourceGroupName -VM $target -IdentityType SystemAssigned | Out-Null
        }

        # Install the new agent and connect it to the rule before removing anything
        Set-AzVMExtension -ExtensionName "AzureMonitorWindowsAgent" -ResourceGroupName $vm.ResourceGroupName -VMName $vm.Name `
            -Publisher "Microsoft.Azure.Monitor" `
            -ExtensionType "AzureMonitorWindowsAgent" `
            -TypeHandlerVersion "1.0" `
            -EnableAutomaticUpgrade $true `
            -Location $vm.Location | Out-Null

        New-AzDataCollectionRuleAssociation -AssociationName $associationName -ResourceUri $vm.Id `
            -DataCollectionRuleId $DataCollectionRuleId | Out-Null

        # Match on type, since an extension's name can differ from VM to VM
        $extensions = Get-AzVMExtension -ResourceGroupName $vm.ResourceGroupName -VMName $vm.Name

        # Without enableAMA, the Dependency agent keeps sending to the retired agent
        $dependencyAgent = $extensions | Where-Object { $_.ExtensionType -eq "DependencyAgentWindows" }
        if ($dependencyAgent -and -not $RemoveDependencyAgent) {
            Set-AzVMExtension -ExtensionName $dependencyAgent.Name -ResourceGroupName $vm.ResourceGroupName -VMName $vm.Name `
                -Publisher "Microsoft.Azure.Monitoring.DependencyAgent" `
                -ExtensionType "DependencyAgentWindows" `
                -TypeHandlerVersion "9.10" `
                -Settings @{ enableAMA = "true" } `
                -Location $vm.Location | Out-Null
        }

        $extensions | Where-Object { $_.ExtensionType -in $retiredExtensions } | ForEach-Object {
            Remove-AzVMExtension -ResourceGroupName $vm.ResourceGroupName -VMName $vm.Name -Name $_.Name -Force | Out-Null
        }

        Write-Output "$($vm.Name) moved to the Azure Monitor Agent."
    }
    catch {
        Write-Warning "$($vm.Name) didn't finish: $($_.Exception.Message)"
    }
}
