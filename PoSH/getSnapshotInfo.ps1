<#
.SYNOPSIS
    Exports details for every disk snapshot in an Azure tenant to a CSV file.

.DESCRIPTION
    Loops through every subscription the signed-in account can see, then collects each snapshot's
    name, resource group, creation date, and source disk ID.
    Update the $path variable before running.

.EXAMPLE
    .\getSnapshotInfo.ps1

.NOTES
    Author: Shannon Eldridge-Kuehn
    Date:   2024-04-21
    Requirements:
        - Az PowerShell module
        - Reader on the target subscriptions
#>

# Login to Azure
Connect-AzAccount

$path = "c:\Your\Path\Here\snapshotInfo.csv"

# Initialize an empty array to store snapshot information
$snapshotInfo = @()

# Get all subscriptions
$subscriptions = Get-AzSubscription

# Loop through each subscription
foreach ($subscription in $subscriptions) {
    # Select the subscription
    Select-AzSubscription -SubscriptionId $subscription.Id

    # Get all snapshots in the subscription
    $snapshots = Get-AzSnapshot

    # Loop through each snapshot
    foreach ($snapshot in $snapshots) {

        # Add snapshot details to the array
        $snapshotInfo += [PSCustomObject]@{
            SnapshotName = $snapshot.Name
            ResourceGroup = $snapshot.ResourceGroupName
            CreationDate = $snapshot.TimeCreated
            SnapshotDiskId = $snapshot.CreationData.SourceResourceId
            SubscriptionName = $subscription.Name
            SubscriptionId = $subscription.Id
            
        }
    }
}

# Export snapshot information to a CSV file
$snapshotInfo | Export-Csv -Path $path -NoTypeInformation

# Print a success message
Write-Host "CSV file with snapshot information has been created."
