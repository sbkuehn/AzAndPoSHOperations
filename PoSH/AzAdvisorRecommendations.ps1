<#
.SYNOPSIS
    Exports Azure Advisor recommendations to a CSV file.

.DESCRIPTION
    Signs in to Azure, loops through your subscriptions, then exports Advisor recommendations to one CSV.
    Each row includes the subscription, affected resource, impact, category, plus the short description
    of the fix. Every subscription you can see is included unless you name the ones you want.

.PARAMETER ExportFile
    Full file path where the CSV output should be saved. An existing file is replaced.

.PARAMETER SubscriptionName
    One or more subscription names or IDs. Leave out to include every subscription you can see.

.EXAMPLE
    .\AzAdvisorRecommendations.ps1 -ExportFile "C:\Temp\advisor.csv"

.EXAMPLE
    .\AzAdvisorRecommendations.ps1 -ExportFile "C:\Temp\advisor.csv" -SubscriptionName "Production","Development"

.NOTES
    Author:  Shannon Eldridge-Kuehn
    Date:    2023-05-26
    Updated: 2027-01-01
    Requirements:
        - Az PowerShell module (Az.Accounts, Az.Advisor)
        - Reader on the target subscriptions
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$ExportFile,

    [string[]]$SubscriptionName
)

Connect-AzAccount -ErrorAction Stop | Out-Null

if (-not $SubscriptionName) {
    $SubscriptionName = (Get-AzSubscription).Id
}

$results = foreach ($sub in $SubscriptionName) {
    try {
        $context = Set-AzContext -Subscription $sub -ErrorAction Stop
        Get-AzAdvisorRecommendation -ErrorAction Stop |
            Select-Object @{Name = "Subscription"; Expression = { $context.Subscription.Name }},
                ResourceMetaDataResourceId, ImpactedValue, ImpactedField, Impact, Category, ShortDescriptionSolution
    } catch {
        Write-Warning "Skipping ${sub}: $_"
    }
}

$results | Export-Csv -Path $ExportFile -NoTypeInformation
Write-Host "Exported $(@($results).Count) recommendations to $ExportFile"
