<#
.SYNOPSIS
    Registers every available Azure resource provider.

.DESCRIPTION
    Loops through the subscriptions the signed-in account can see, registering every available resource provider.

    The script does not switch subscriptions inside the loop, which means registration happens in the current
    subscription. Run Set-AzContext first to choose the right one.

.EXAMPLE
    .\regResourceProvid.ps1

.NOTES
    Author: Shannon Eldridge-Kuehn
    Date:   2023-06-29
    Requirements:
        - Az PowerShell module
        - Contributor or Owner rights on the target subscription
#>

$subs = Get-AzSubscription
ForEach ($sub in $subs){
    Get-AzResourceProvider -ListAvailable | ForEach-Object{Register-AzResourceProvider -ProviderNamespace $_.ProviderNamespace}
}
