<#
.SYNOPSIS
    Creates an Azure Key Vault with an access policy for an admin user.

.DESCRIPTION
    Creates a resource group, then a Key Vault enabled for disk encryption, deployment, and template deployment.
    The last step gives the admin user full permissions to keys, secrets, certificates, and storage.
    The vault uses access policies instead of Azure RBAC.

.PARAMETER subscriptionName
    The name of the subscription that will hold the Key Vault.

.PARAMETER resourceGroupName
    The name of the resource group to create.

.PARAMETER keyVaultName
    The name of the Key Vault. Key Vault names must be globally unique.

.PARAMETER location
    The Azure region for the resource group and Key Vault.

.PARAMETER keyVaultAdminUser
    The user principal name of the person who will manage the vault.

.EXAMPLE
    .\createKeyVault.ps1 -subscriptionName "My Subscription" -resourceGroupName "rg-keyvault" `
                         -keyVaultName "kv-demo-001" -location "eastus" `
                         -keyVaultAdminUser "admin@yourdomainname.com"

.NOTES
    Author: Shannon Eldridge-Kuehn
    Date:   2021-08-26
    Updated: 2026-12-23
    Requirements:
        - Az PowerShell module (Az.KeyVault 6.0.0 or later)
        - Contributor or Owner rights on the target subscription
#>

param(
        [Parameter(Mandatory=$true)]
        [string] $subscriptionName,
        [Parameter(Mandatory=$true)]
        [string] $resourceGroupName,
        [Parameter(Mandatory=$true)]
        [string] $keyVaultName,
        [Parameter(Mandatory=$true)]
        [string] $location,
        [Parameter(Mandatory=$true)]
        [string] $keyVaultAdminUser
)

# Login to Azure
Login-AzAccount

# Select the appropriate subscription
Select-AzSubscription -SubscriptionName $subscriptionName

# Make sure the Key Vault provider is available (commented out - if not registered, uncomment the line below and run in PowerShell):
# Register-AzResourceProvider -ProviderNamespace Microsoft.KeyVault

# Create the Resource Group
New-AzResourceGroup -Name $resourceGroupName -Location $location

# New vaults use Azure RBAC by default (Az.KeyVault 6.0.0 and later), which ignores access policies.
# -DisableRbacAuthorization keeps this vault on access policies, since the last step sets one.
# Create the Key Vault (enabling it for Disk Encryption, Deployment and Template Deployment)
New-AzKeyVault -VaultName $keyVaultName -ResourceGroupName $resourceGroupName -Location $location `
    -EnabledForDiskEncryption -EnabledForDeployment -EnabledForTemplateDeployment -DisableRbacAuthorization

# Set access policy for Key Vault
Set-AzKeyVaultAccessPolicy -VaultName $keyVaultName -ResourceGroupName $resourceGroupName -UserPrincipalName $keyVaultAdminUser `
-PermissionsToKeys decrypt,encrypt,unwrapKey,wrapKey,verify,sign,get,list,update,create,import,delete,backup,restore,recover,purge `
-PermissionsToSecrets get,list,set,delete,backup,restore,recover,purge `
-PermissionsToCertificates get,list,delete,create,import,update,managecontacts,getissuers,listissuers,setissuers,deleteissuers,manageissuers,recover,purge,backup,restore `
-PermissionsToStorage get,list,delete,set,update,regeneratekey,getsas,listsas,deletesas,setsas,recover,backup,restore,purge 
