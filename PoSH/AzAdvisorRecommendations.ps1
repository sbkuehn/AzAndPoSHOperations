<#
.SYNOPSIS
    Exports Azure Advisor recommendations to a CSV file.

.DESCRIPTION
    Signs in to Azure, loops through a list of subscriptions, then exports Advisor recommendations to CSV.
    Each row includes the affected resource, impact, category, plus the short description of the fix.
    Update the subscription names and the export path before running.

.EXAMPLE
    .\AzAdvisorRecommendations.ps1

.NOTES
    Author: Shannon Eldridge-Kuehn
    Date:   2023-05-26
    Requirements:
        - Az PowerShell module (Az.Accounts, Az.Advisor)
        - Reader on the target subscriptions
#>

Connect-AzAccount
$subs = @('Shannon Pay-As-You-Go - Subscription','Shannon - Microsoft Partner Network Subscription')
ForEach ($sub in $subs) {
    Set-AzContext -Subscription $sub | Out-Null
    Get-AzAdvisorRecommendation | Select-Object ResourceMetaDataResourceId, ImpactedValue, ImpactedField, Impact, Category, ShortDescriptionSolution `
    | Export-Csv c:\users\ShannonKuehn\export.csv -NoTypeInformation -Append 
}
