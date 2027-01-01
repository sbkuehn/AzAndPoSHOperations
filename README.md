# Azure and PowerShell Operations

Scripts, queries, and templates I use for day-to-day Azure or Windows Server operations. Most of them started as a fix for something I needed to do more than once.

**Author:** Shannon Eldridge-Kuehn  
**Last updated:** December 24, 2026

## What's here

| Location | What you'll find |
| --- | --- |
| [`PoSH`](PoSH) | PowerShell scripts for Azure, Active Directory, and Windows Server |
| `*.kql` | Log Analytics queries |
| `*.json` | Azure Policy definitions and ARM templates |
| `*.sh` | Azure CLI scripts |

## Getting started

Clone the repo:

```powershell
git clone https://github.com/sbkuehn/AzAndPoSHOperations.git
cd AzAndPoSHOperations
```

Install the Az module, then sign in:

```powershell
Install-Module Az -Scope CurrentUser
Connect-AzAccount
Set-AzContext -Subscription "<subscription name or ID>"
```

Every PowerShell script has built-in help covering its parameters, requirements, and an example:

```powershell
Get-Help .\PoSH\resizeVm.ps1 -Full
```

Some scripts need more than the Az module:

- Resource Graph scripts need `Az.ResourceGraph`, which installs separately.
- Active Directory scripts need the ActiveDirectory module on a domain-joined machine.
- Scripts that reach other servers need PowerShell remoting turned on.
- DNS scripts need the DnsServer module.

## Before you run anything

Try each script in a test environment first. Several have placeholder paths, subscription names, or workspace IDs to replace at the top.

A few deserve extra care:

| Script | What to know |
| --- | --- |
| [`softDeleteBkup.ps1`](PoSH/softDeleteBkup.ps1) | Deletes backup recovery points for the VMs you name. You can undo it only during the soft delete period. |
| [`removeUnknownContribs.ps1`](PoSH/removeUnknownContribs.ps1) | Removes role assignments without asking for confirmation. |
| [`resizeVm.ps1`](PoSH/resizeVm.ps1) | Powers off the VM during the resize. |
| [`vNetPeering.ps1`](PoSH/vNetPeering.ps1) | Has a create section followed by a remove section. Run only the one you need. |
| [`enforce-tls-1-2-all-adds-winsvrs.ps1`](PoSH/enforce-tls-1-2-all-adds-winsvrs.ps1) | Changes the registry on every Windows server in Active Directory. Run it with `-WhatIf` first, then try one server with `-ComputerName`. |
| [`regResourceProvid.ps1`](PoSH/regResourceProvid.ps1) | Registers providers in the current subscription only. |
| [`CleanUpPoSH.ps1`](PoSH/CleanUpPoSH.ps1) | Uninstalls every AzureRM and Az module on the machine. |

## PowerShell scripts

### Virtual machines

| Script | What it does |
| --- | --- |
| [`diskSpaceUtil.ps1`](PoSH/diskSpaceUtil.ps1) | Exports disk usage for Windows VMs found through Active Directory or Azure |
| [`enableAzBootDiagAll.ps1`](PoSH/enableAzBootDiagAll.ps1) | Turns on boot diagnostics for every VM in a tenant |
| [`removeVmExt.ps1`](PoSH/removeVmExt.ps1) | Removes an extension from a VM |
| [`resizeVm.ps1`](PoSH/resizeVm.ps1) | Resizes a VM |
| [`vmssExtension.ps1`](PoSH/vmssExtension.ps1) | Adds an extension to a VM Scale Set |

### Storage, disks, and backup

| Script | What it does |
| --- | --- |
| [`blobStorageInventory.ps1`](PoSH/blobStorageInventory.ps1) | Exports Blob Storage accounts with their used capacity |
| [`getDiskInfo.ps1`](PoSH/getDiskInfo.ps1) | Exports every managed disk in a tenant |
| [`getSnapshotInfo.ps1`](PoSH/getSnapshotInfo.ps1) | Exports every disk snapshot in a tenant |
| [`getDiskandSnapshotInfo.ps1`](PoSH/getDiskandSnapshotInfo.ps1) | Exports VM disks and snapshots to one file |
| [`getStorResID.ps1`](PoSH/getStorResID.ps1) | Gets the resource ID of a storage account |
| [`softDeleteBkup.ps1`](PoSH/softDeleteBkup.ps1) | Stops backup for the VMs you name, then deletes their recovery points |

### Monitoring and Microsoft Sentinel

| Script | What it does |
| --- | --- |
| [`checkLASolutions.ps1`](PoSH/checkLASolutions.ps1) | Lists the Log Analytics solutions in a resource group |
| [`logAnalyticsInventory.ps1`](PoSH/logAnalyticsInventory.ps1) | Creates an inventory of Log Analytics workspaces |
| [`moveMonitoring.ps1`](PoSH/moveMonitoring.ps1) | Moves Windows VMs from the retired Log Analytics agent to the Azure Monitor Agent |
| [`removeSecurityInsights.ps1`](PoSH/removeSecurityInsights.ps1) | Removes Microsoft Sentinel from a workspace |

### Identity, security, and governance

| Script | What it does |
| --- | --- |
| [`AzAdvisorRecommendations.ps1`](PoSH/AzAdvisorRecommendations.ps1) | Exports Azure Advisor recommendations |
| [`createKeyVault.ps1`](PoSH/createKeyVault.ps1) | Creates a Key Vault with an access policy for an admin |
| [`createManagedIdentity.ps1`](PoSH/createManagedIdentity.ps1) | Creates a user-assigned managed identity |
| [`ExportCertificatetoHybridRunbookWorker.ps1`](PoSH/ExportCertificatetoHybridRunbookWorker.ps1) | Confirms a hybrid worker can sign in with a managed identity |
| [`removeUnknownContribs.ps1`](PoSH/removeUnknownContribs.ps1) | Removes Contributor assignments left behind by deleted identities |

### Deployment and networking

| Script | What it does |
| --- | --- |
| [`check-api-versions-azure-regions.ps1`](PoSH/check-api-versions-azure-regions.ps1) | Looks up regions, resource providers, and API versions |
| [`deplArmTmpl.ps1`](PoSH/deplArmTmpl.ps1) | Deploys an ARM template to a resource group |
| [`regResourceProvid.ps1`](PoSH/regResourceProvid.ps1) | Registers every available resource provider |
| [`vNetPeering.ps1`](PoSH/vNetPeering.ps1) | Creates or removes virtual network peering |

### Windows Server and Active Directory

| Script | What it does |
| --- | --- |
| [`convertAddsDnstoPiholeFormat.ps1`](PoSH/convertAddsDnstoPiholeFormat.ps1) | Converts DNS A records to a Pi-hole hosts file |
| [`exportDnsRecordsADDS.ps1`](PoSH/exportDnsRecordsADDS.ps1) | Exports DNS A records |
| [`enforce-tls-1-2.ps1`](PoSH/enforce-tls-1-2.ps1) | Turns on TLS 1.2 for the local machine |
| [`enforce-tls-1-2-all-adds-winsvrs.ps1`](PoSH/enforce-tls-1-2-all-adds-winsvrs.ps1) | Turns on TLS 1.2 for every Windows server in Active Directory |
| [`force-wsus-checkin.ps1`](PoSH/force-wsus-checkin.ps1) | Forces Windows computers to report in to WSUS |
| [`getAllInstalledSoftware.ps1`](PoSH/getAllInstalledSoftware.ps1) | Exports the software installed on the local machine |
| [`install-msft-edge.ps1`](PoSH/install-msft-edge.ps1) | Installs Microsoft Edge on Windows computers |
| [`remove-ie.ps1`](PoSH/remove-ie.ps1) | Removes Internet Explorer from Windows computers |
| [`use-chocolatey.ps1`](PoSH/use-chocolatey.ps1) | Installs PowerShell Core with Chocolatey |

### PowerShell module cleanup

| Script | What it does |
| --- | --- |
| [`CleanUpPoSH.ps1`](PoSH/CleanUpPoSH.ps1) | Uninstalls every AzureRM and Az module |
| [`workflowCleanUpPoSH.ps1`](PoSH/workflowCleanUpPoSH.ps1) | Uninstalls the Az modules in parallel (Windows PowerShell 5.1 only) |

## Log Analytics queries

Paste these into the Logs blade of a Log Analytics workspace. The disk queries need VM insights sending performance data to the workspace.

| Query | What it shows |
| --- | --- |
| [`diskUsageMetrics.kql`](diskUsageMetrics.kql) | Free, used, and total space for each VM disk |
| [`diskUsageMetricsMultiLA.kql`](diskUsageMetricsMultiLA.kql) | Free and used disk space across several workspaces |
| [`logAnalyticsIngestion.kql`](logAnalyticsIngestion.kql) | Billable data ingested over the last 30 days |

## Policies and templates

| File | What it does |
| --- | --- |
| [`azPolicyAuditBootDiag.json`](azPolicyAuditBootDiag.json) | Audits VMs without boot diagnostics |
| [`azPolicyDenyVMwoBootDiag.json`](azPolicyDenyVMwoBootDiag.json) | Blocks new VMs without boot diagnostics |
| [`boot-diag.json`](boot-diag.json) | DeployIfNotExists policy for boot diagnostics |
| [`boot-diag-parms.json`](boot-diag-parms.json) | Parameters for the DeployIfNotExists policy |
| [`depl-LogAnalytAzureAutom.json`](depl-LogAnalytAzureAutom.json) | ARM template for a Log Analytics workspace linked to an Automation account |
| [`depl-LogAnalytAzureAutom-params.json`](depl-LogAnalytAzureAutom-params.json) | Parameters for the ARM template |

## Azure CLI

| Script | What it does |
| --- | --- |
| [`removeSecurityInsightsAzCLI.sh`](removeSecurityInsightsAzCLI.sh) | Removes Microsoft Sentinel from a Log Analytics workspace |

## License

Released under the [MIT License](license). Some of the older scripts also carry a Microsoft sample code notice in their headers.
