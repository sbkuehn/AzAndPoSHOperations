<#
.SYNOPSIS
    Forces Windows computers in Active Directory to report in to WSUS.

.DESCRIPTION
    Gets every Windows computer from Active Directory, opens a remote session to each one, runs an update
    search, then tells the Windows Update client to report its status.

.EXAMPLE
    .\force-wsus-checkin.ps1

.NOTES
    Author: Shannon Eldridge-Kuehn
    Date:   2022-10-21
    Requirements:
        - Active Directory module, run from a domain-joined machine
        - PowerShell remoting turned on for the target servers
#>

Import-Module ActiveDirectory
$servers = Get-ADComputer -Filter {OperatingSystem -like "*Windows*"}
ForEach($server in $servers){
    $session = (New-PSSession -ComputerName $server.DNSHostName)
        Invoke-Command -Session $session -ScriptBlock {
            $updateSession = New-Object -com "Microsoft.Update.Session"; $updates=$updateSession.CreateupdateSearcher().Search($criteria).Updates
            wuauclt.exe /reportnow
    }
    Write-Host -ForegroundColor Green Forced WSUS report-in on $server.DNSHostName
}
