<#
.SYNOPSIS
    Installs PowerShell Core on Windows computers in Active Directory with Chocolatey.

.DESCRIPTION
    Gets every Windows computer from Active Directory, opens a remote session to each one, then uses
    Chocolatey to install the powershell-core package.

.EXAMPLE
    .\use-chocolatey.ps1

.NOTES
    Author: Shannon Eldridge-Kuehn
    Date:   2023-04-16
    Requirements:
        - Active Directory module, run from a domain-joined machine
        - PowerShell remoting turned on for the target servers
        - Chocolatey installed on the target servers
#>

Import-Module ActiveDirectory
$servers = Get-ADComputer -Filter {OperatingSystem -like "*Windows*"}
ForEach ($server in $servers){
    $session = New-PSSession -ComputerName $server.Name
        Invoke-Command -Session $session -ScriptBlock {
            choco install powershell-core -y             
    }
    Enter-PSSession -Session $session 
    Exit-PSSession
    Write-Host -ForegroundColor Green Installed PowerShell Core on $server.DNSHostName
}
