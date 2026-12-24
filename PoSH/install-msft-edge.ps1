<#
.SYNOPSIS
    Installs Microsoft Edge on Windows computers in Active Directory.

.DESCRIPTION
    Gets every Windows computer from Active Directory, copies the Edge enterprise MSI to the C: drive
    of each one, then runs a silent install through a remote session.
    Update the $sourcePath variable before running.

.EXAMPLE
    .\install-msft-edge.ps1

.NOTES
    Author: Shannon Eldridge-Kuehn
    Date:   2022-09-26
    Requirements:
        - Active Directory module, run from a domain-joined machine
        - PowerShell remoting turned on for the target servers
        - Administrator rights on the target servers
#>

Import-Module ActiveDirectory
$servers = Get-ADComputer -Filter {OperatingSystem -like "*Windows*"}
$sourcePath = "\\shanutils\Utils\Software\Edge-Chromium\MicrosoftEdgeEnterpriseX64.msi"
ForEach ($server in $servers){
    Copy-Item -Path $sourcePath -Destination \\$($server.Name)\c$\ -Verbose -WarningAction Ignore -ErrorAction Ignore
    $session = New-PSSession -ComputerName $server.Name
        Invoke-Command -Session $session -ScriptBlock {
            $process = New-Object System.Diagnostics.Process  
            $process.StartInfo.FileName = "C:\MicrosoftEdgeEnterpriseX64.msi"
            $process.StartInfo.Arguments = " /qn"
            $process.Start()             
    }
    Enter-PSSession -Session $session 
    Exit-PSSession
    Write-Host -ForegroundColor Green Installed Microsoft Edge on $server.DNSHostName
}
