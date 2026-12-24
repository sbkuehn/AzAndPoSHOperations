# SYNOPSIS
#   Removes the Microsoft Sentinel (SecurityInsights) solution from a Log Analytics workspace.
#
# DESCRIPTION
#   Uses the Azure CLI to delete the SecurityInsights solution. The workspace stays in place.
#   Update the resource group and workspace names before running.
#
# NOTES
#   Author: Shannon Eldridge-Kuehn
#   Date:   2025-08-24
#   Requirements:
#     - Azure CLI with the log-analytics-solution extension
#     - Contributor or higher on the resource group

# Assign values to variables
ResourceGroupName=nameOfResourceGroup
LogAnalyticsWorkspace=nameOfLogAnalyticsWorkspace

az monitor log-analytics solution delete \
  --resource-group $ResourceGroupName \
  --workspace-name $LogAnalyticsWorkspace \
  --name SecurityInsights
