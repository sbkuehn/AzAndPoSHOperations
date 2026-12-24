<#
.SYNOPSIS
    Turns off soft delete on a Recovery Services vault, then deletes its backup items.

.DESCRIPTION
    Finds the Recovery Services vaults in the current subscription, then turns off soft delete on the first one.
    The script lists the Azure VM backup items in that vault, then stops protection for the first two.
    Their recovery points are deleted permanently.

    Check which vault comes back first before running.

.EXAMPLE
    .\softDeleteBkup.ps1

.NOTES
    Author: Shannon Eldridge-Kuehn
    Date:   2020-08-27
    Requirements:
        - Az PowerShell module (Az.RecoveryServices)
        - Backup Contributor or higher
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

$vault = Get-AzRecoveryServicesVault
$vaultId = $vault[0]
$vaultId.ID

Set-AzRecoveryServicesVaultProperty -VaultId $vaultId.ID -SoftDeleteFeatureState Disable

Get-AzRecoveryServicesBackupItem -BackupManagementType AzureVM -WorkloadType AzureVM -VaultId $vaultId.ID
$BackupItem = Get-AzRecoveryServicesBackupItem -BackupManagementType AzureVM -WorkloadType AzureVM -VaultId $vaultId.ID

$Backup1 = $BackupItem[0]
$Backup2 = $BackupItem[1]

Disable-AzRecoveryServicesBackupProtection -Item $Backup1 -RemoveRecoveryPoints -VaultId $vaultId -Force
Disable-AzRecoveryServicesBackupProtection -Item $Backup2 -RemoveRecoveryPoints -VaultId $vaultId -Force
