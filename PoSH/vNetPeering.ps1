<#
.SYNOPSIS
    Creates or removes peering between two Azure virtual networks.

.DESCRIPTION
    The first section peers two virtual networks in both directions, within a region or across regions.
    Gateway transit is allowed, with the second network using the first network's gateway.
    The second section removes both peerings.

    Run only the section you need. Running the whole script creates the peerings, then removes them.

.PARAMETER rg1
    The resource group that holds the first virtual network.

.PARAMETER rg2
    The resource group that holds the second virtual network.

.PARAMETER virtualNetwork1
    The name of the first virtual network, which has the gateway.

.PARAMETER virtualNetwork2
    The name of the second virtual network.

.PARAMETER peerName1
    The name of the peering from the first network to the second.

.PARAMETER peerName2
    The name of the peering from the second network to the first.

.EXAMPLE
    .\vNetPeering.ps1 -rg1 "rg-hub" -rg2 "rg-spoke" `
                      -virtualNetwork1 "vnet-hub" -virtualNetwork2 "vnet-spoke" `
                      -peerName1 "hub-to-spoke" -peerName2 "spoke-to-hub"

.NOTES
    Author: Shannon Eldridge-Kuehn
    Date:   2021-08-26
    Requirements:
        - Az PowerShell module
        - Network Contributor on both virtual networks
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$rg1,
    [Parameter(Mandatory=$true)]
    [string]$rg2,
    [Parameter(Mandatory=$true)]
    [string]$virtualNetwork1,
    [Parameter(Mandatory=$true)]
    [string]$virtualNetwork2,
    [Parameter(Mandatory=$true)]
    [string]$peerName1,
    [Parameter(Mandatory=$true)]
    [string]$peerName2
)

# Establishes vNet Peering (global or regional)
$vnet1 = Get-AzVirtualNetwork -ResourceGroupName $rg1 -Name $virtualNetwork1 
$vnet2 = Get-AzVirtualNetwork -ResourceGroupName $rg2 -Name $virtualNetwork2
Add-AzVirtualNetworkPeering -Name $peerName1 -VirtualNetwork $vnet1 -RemoteVirtualNetworkId $vnet2.Id -AllowGatewayTransit -AllowForwardedTraffic
Add-AzVirtualNetworkPeering -Name $peerName2 -VirtualNetwork $vnet2 -RemoteVirtualNetworkId $vnet1.Id -AllowGatewayTransit -AllowForwardedTraffic -UseRemoteGateways

# Removes vNet Peering (global or regional)
Remove-AzVirtualNetworkPeering -ResourceGroupName $rg1 -VirtualNetworkName $virtualNetwork1 -Name $peerName1 
Remove-AzVirtualNetworkPeering -ResourceGroupName $rg2 -VirtualNetworkName $virtualNetwork2 -Name $peerName2
