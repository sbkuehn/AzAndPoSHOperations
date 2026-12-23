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
