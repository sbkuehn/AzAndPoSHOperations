<#
.SYNOPSIS
    Stops backup for the Azure VMs you name, then deletes their recovery points.

.DESCRIPTION
    Earlier versions turned off soft delete first. Azure no longer allows that in its public regions, so deleted
    backups now stay in a soft-deleted state for the vault's retention period, which is 14 days by default.
    You can still bring them back during that time. After that they're gone for good.

    Add -WhatIf to see what would be deleted without touching anything.

.PARAMETER vaultName
    The Recovery Services vault that holds the backups.

.PARAMETER vmName
    One or more VMs to stop backing up.

.EXAMPLE
    .\softDeleteBkup.ps1 -vaultName "rsv-demo" -vmName "vm-app-01","vm-app-02" -WhatIf

.NOTES
    Author: Shannon Eldridge-Kuehn
    Date:   2020-08-27
    Updated: 2026-12-27
    Requirements:
        - Az PowerShell module (Az.RecoveryServices)
        - Backup Contributor or higher

.LINK
    https://learn.microsoft.com/azure/backup/secure-by-default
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

[CmdletBinding(SupportsShouldProcess, ConfirmImpact = "High")]
param(
    [Parameter(Mandatory=$true)]
    [string] $vaultName,
    [Parameter(Mandatory=$true)]
    [string[]] $vmName
)

$ErrorActionPreference = 'Stop'

$vault = @(Get-AzRecoveryServicesVault | Where-Object { $_.Name -eq $vaultName })
if ($vault.Count -ne 1) { throw "Found $($vault.Count) vaults named $vaultName in this subscription. Check Get-AzContext." }

$items = Get-AzRecoveryServicesBackupItem -BackupManagementType AzureVM -WorkloadType AzureVM -VaultId $vault[0].ID

foreach ($name in $vmName) {
    # A backup item's name ends in the resource group, then the VM name, separated by semicolons
    $found = @($items | Where-Object { ($_.Name -split ';')[-1] -eq $name })
    if ($found.Count -ne 1) {
        Write-Warning "Found $($found.Count) backup items for $name, so nothing was changed for it."
        continue
    }

    if ($PSCmdlet.ShouldProcess($name, "Stop backup and delete recovery points")) {
        Disable-AzRecoveryServicesBackupProtection -Item $found[0] -RemoveRecoveryPoints -VaultId $vault[0].ID -Force | Out-Null
        Write-Output "$name is no longer backed up. Its recovery points are soft-deleted."
    }
}
