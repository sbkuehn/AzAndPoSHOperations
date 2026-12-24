<#
.SYNOPSIS
    Removes Contributor role assignments that belong to deleted identities.

.DESCRIPTION
    Finds role assignments with an object type of Unknown, which usually means the user, group, or service
    principal was deleted. The script then removes the Contributor assignment for each one.
    Only the current subscription is checked.

.EXAMPLE
    .\removeUnknownContribs.ps1

.NOTES
    Author: Shannon Eldridge-Kuehn
    Date:   2023-04-16
    Requirements:
        - Az PowerShell module
        - Owner or User Access Administrator on the target subscription
#>

$unknownContributors = Get-AzRoleAssignment | Where-Object -Property ObjectType -eq "Unknown"
ForEach ($unknownContributor in $unknownContributors){
    Remove-AzRoleAssignment -ObjectId $unknownContributor.ObjectId -RoleDefinitionName "Contributor"
}
