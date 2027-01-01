<#
.SYNOPSIS
    Enables Boot Diagnostics for all Virtual Machines across all subscriptions in a single Azure tenant.

.DESCRIPTION
    Signs in to Azure, loops through every subscription the account can see, then turns on Boot Diagnostics
    for each VM that doesn't have it. Logs and screenshots go to Azure's managed storage, which means there
    are no storage accounts to create, name, or clean up.

    VMs that already have Boot Diagnostics turned on are left alone, including any that use their own
    storage account.

    Add -WhatIf to list the VMs that would change without touching them.

.EXAMPLE
    .\enableAzBootDiagAll.ps1 -WhatIf
    Lists every VM that would change.

.EXAMPLE
    .\enableAzBootDiagAll.ps1
    Turns on Boot Diagnostics everywhere the signed-in account can reach.

.NOTES
    Author:  Shannon Eldridge-Kuehn
    Date:    2025-08-19
    Updated: 2027-01-01
    Version: 2.0
    Requirements:
        - PowerShell 7 recommended
        - Az PowerShell modules
        - Virtual Machine Contributor or higher on the target subscriptions
    Earlier versions created one storage account per region, which failed in regions with long names
    or when the VMs were spread across resource groups.

.LINK
    https://learn.microsoft.com/azure/virtual-machines/boot-diagnostics
#>

[CmdletBinding(SupportsShouldProcess)]
param()

# Ensure Az module is loaded
if (-not (Get-Module -ListAvailable -Name Az.Compute)) {
    Write-Error "Az PowerShell modules are required. Install-Module Az -Scope CurrentUser"
    exit 1
}

# Connect to Azure
try {
    Connect-AzAccount -WhatIf:$false -ErrorAction Stop | Out-Null
} catch {
    Write-Error "Failed to authenticate to Azure: $_"
    exit 1
}

# Retrieve all subscriptions in the tenant you signed in to
$subscriptions = Get-AzSubscription -TenantId (Get-AzContext).Tenant.Id
if (-not $subscriptions) {
    Write-Warning "No subscriptions found for the current tenant."
    exit 0
}

foreach ($sub in $subscriptions) {
    Write-Host "===== Processing Subscription: $($sub.Name) =====" -ForegroundColor Cyan
    try {
        Set-AzContext -Subscription $sub.Id -WhatIf:$false -ErrorAction Stop | Out-Null
    } catch {
        Write-Warning "Failed to set context for subscription $($sub.Name). Skipping."
        continue
    }

    # Retrieve all VMs in the subscription
    $vms = Get-AzVM
    if (-not $vms) {
        Write-Host "No VMs found in subscription $($sub.Name)." -ForegroundColor DarkGray
        continue
    }

    foreach ($vm in $vms) {
        # Skip if already enabled
        if ($vm.DiagnosticsProfile.BootDiagnostics.Enabled) {
            Write-Host "$($vm.Name): already enabled" -ForegroundColor Green
            continue
        }

        if (-not $PSCmdlet.ShouldProcess("$($vm.Name) in $($vm.ResourceGroupName)", "Enable Boot Diagnostics")) { continue }

        try {
            $target = Get-AzVM -ResourceGroupName $vm.ResourceGroupName -Name $vm.Name -ErrorAction Stop

            # Clear any leftover storage account so Azure uses managed storage
            if ($target.DiagnosticsProfile.BootDiagnostics) {
                $target.DiagnosticsProfile.BootDiagnostics.StorageUri = $null
            }
            Set-AzVMBootDiagnostic -VM $target -Enable -ErrorAction Stop | Out-Null

            # The line above only changes the local copy, so save it to Azure
            Update-AzVM -ResourceGroupName $vm.ResourceGroupName -VM $target -ErrorAction Stop | Out-Null

            Write-Host "$($vm.Name): enabled" -ForegroundColor Green
        } catch {
            Write-Warning "$($vm.Name): failed to enable boot diagnostics. $_"
        }
    }
}
