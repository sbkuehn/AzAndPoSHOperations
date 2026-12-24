<#
.SYNOPSIS
    Removes Internet Explorer from Windows computers in Active Directory.

.DESCRIPTION
    Lists the Internet Explorer feature on the local machine, gets every Windows computer from
    Active Directory, then turns off the Internet Explorer optional feature on each one.
    A restart may be needed to finish the removal.

.EXAMPLE
    .\remove-ie.ps1

.NOTES
    Author: Shannon Eldridge-Kuehn
    Date:   2022-09-24
    Requirements:
        - Active Directory module, run from a domain-joined machine
        - PowerShell remoting turned on for the target servers
        - Administrator rights on the target servers
#>

Get-WindowsOptionalFeature -Online -FeatureName *explorer*
Import-Module ActiveDirectory
$servers = Get-ADComputer -Filter {OperatingSystem -like "*Windows*"}
ForEach ($server in $servers){
        Invoke-Command -ComputerName $server.DNSHostName -ScriptBlock {
        Disable-WindowsOptionalFeature -Online -FeatureName Internet-Explorer-Optional-amd64 -ErrorAction SilentlyContinue
    }
    Write-Host -ForegroundColor Green Removed Internet Explorer on $server.DNSHostName
}
