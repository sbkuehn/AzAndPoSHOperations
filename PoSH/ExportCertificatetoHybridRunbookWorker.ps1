<#
.SYNOPSIS
  Confirms a hybrid worker can sign in to Azure with a managed identity.

.DESCRIPTION
  This runbook used to export the Run As certificate from an Azure Automation account to a hybrid worker.
  Azure Automation retired Run As accounts on September 30, 2023, which means there's no certificate left to export.
  Managed identities replaced them. There's no certificate or password to store or rotate.

  Before you run this:
    1. Turn on the system-assigned managed identity for the Automation account.
       If the hybrid worker is an Azure VM, you can use the VM's managed identity instead.
    2. Give that identity the Reader role (or whatever your runbooks need) on the right scope.
    3. Install the Az.Accounts and Az.Automation modules on the hybrid worker.
  Then run this runbook on the hybrid worker.

  In your other runbooks, replace the AzureRunAsConnection sign-in with the Connect-AzAccount line below.

.PARAMETER SubscriptionId
  The subscription to check. Leave it out to use the identity's default subscription.

.EXAMPLE
  .\ExportCertificatetoHybridRunbookWorker.ps1 -SubscriptionId "<subscription ID>"

.NOTES
  Author: Shannon Eldridge-Kuehn
  Date:   2019-02-01
  Updated: 2026-12-23

.LINK
  https://learn.microsoft.com/azure/automation/migrate-run-as-accounts-managed-identity
#>

param(
    [string] $SubscriptionId
)

# Stop on errors
$ErrorActionPreference = 'Stop'

# Don't pick up a sign-in left over from another job on this worker
Disable-AzContextAutosave -Scope Process | Out-Null

# Sign in with the managed identity
Connect-AzAccount -Identity | Out-Null

if ($SubscriptionId) {
    Set-AzContext -SubscriptionId $SubscriptionId | Out-Null
}

# List automation accounts to confirm Azure calls are working
Get-AzAutomationAccount | Select-Object AutomationAccountName
