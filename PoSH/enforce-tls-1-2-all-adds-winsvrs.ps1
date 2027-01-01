<#
.SYNOPSIS
    Turns on TLS 1.2 for every Windows server in Active Directory.

.DESCRIPTION
    Finds every enabled Windows Server computer in Active Directory, then connects to each one with PowerShell
    remoting. On each server, the script sets the registry values that make .NET Framework apps use strong
    cryptography, along with the Schannel values that turn on TLS 1.2 for client and server. Each value is
    read back before the server is reported as done.

    Anything else stored in those registry keys is left alone. The script never restarts a server, but the
    changes need a restart to take effect.

    Each server comes back with one of these:
        Updated      The values were set. Restart the server.
        Already set  Nothing needed to change.
        Failed       The Detail column says why.

    Add -WhatIf to list the servers without connecting to any of them.

.PARAMETER ComputerName
    Optional. One or more servers to update, instead of every server in Active Directory.

.PARAMETER ExportFile
    Optional. Full file path for a CSV copy of the results.

.EXAMPLE
    .\enforce-tls-1-2-all-adds-winsvrs.ps1 -WhatIf

.EXAMPLE
    .\enforce-tls-1-2-all-adds-winsvrs.ps1 -ComputerName "server01"

.EXAMPLE
    .\enforce-tls-1-2-all-adds-winsvrs.ps1 -ExportFile "C:\Temp\tls_results.csv"

.NOTES
    Author:  Shannon Eldridge-Kuehn
    Date:    2021-09-01
    Updated: 2027-01-01
    Requirements:
        - Active Directory module, run from a domain-joined machine (not needed with -ComputerName)
        - PowerShell remoting turned on for each server
        - An account with administrator rights on each server
    Versions before 2027 only changed the machine running the script, even though every server was reported
    as enabled. They also emptied the registry keys before writing to them.

.LINK
    https://learn.microsoft.com/entra/identity/hybrid/connect/reference-connect-tls-enforcement
#>

[CmdletBinding(SupportsShouldProcess)]
param(
    [string[]]$ComputerName,

    [string]$ExportFile
)

if (-not $ComputerName) {
    $ComputerName = Get-ADComputer -Filter "OperatingSystem -like '*Windows Server*' -and Enabled -eq 'True'" -Properties DNSHostName -ErrorAction Stop |
        ForEach-Object { if ($_.DNSHostName) { $_.DNSHostName } else { $_.Name } } | Sort-Object
}

$targets = @($ComputerName | Where-Object { $PSCmdlet.ShouldProcess($_, 'Turn on TLS 1.2') })
if (-not $targets) { return }

# Everything in this block runs on the remote server
$enableTls = {
    $ErrorActionPreference = 'Stop'

    $settings = @(
        @{ Path = 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\.NETFramework\v4.0.30319'; Name = 'SystemDefaultTlsVersions'; Value = 1 }
        @{ Path = 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\.NETFramework\v4.0.30319'; Name = 'SchUseStrongCrypto'; Value = 1 }
        @{ Path = 'HKLM:\SOFTWARE\Microsoft\.NETFramework\v4.0.30319'; Name = 'SystemDefaultTlsVersions'; Value = 1 }
        @{ Path = 'HKLM:\SOFTWARE\Microsoft\.NETFramework\v4.0.30319'; Name = 'SchUseStrongCrypto'; Value = 1 }
        @{ Path = 'HKLM:\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols\TLS 1.2\Server'; Name = 'Enabled'; Value = 1 }
        @{ Path = 'HKLM:\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols\TLS 1.2\Server'; Name = 'DisabledByDefault'; Value = 0 }
        @{ Path = 'HKLM:\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols\TLS 1.2\Client'; Name = 'Enabled'; Value = 1 }
        @{ Path = 'HKLM:\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols\TLS 1.2\Client'; Name = 'DisabledByDefault'; Value = 0 }
    )

    try {
        $changed = 0
        foreach ($setting in $settings) {
            # Create the key only when it's missing. New-Item -Force empties a key that already exists.
            if (-not (Test-Path $setting.Path)) { New-Item $setting.Path -Force | Out-Null }

            $current = (Get-ItemProperty -Path $setting.Path).($setting.Name)
            if ($null -ne $current -and $current -eq $setting.Value) { continue }

            New-ItemProperty -Path $setting.Path -Name $setting.Name -Value $setting.Value -PropertyType DWord -Force | Out-Null
            $changed++

            # Read the value back, so a server is never reported as done when it isn't
            $current = (Get-ItemProperty -Path $setting.Path).($setting.Name)
            if ($null -eq $current -or $current -ne $setting.Value) { throw "$($setting.Name) didn't save in $($setting.Path)" }
        }

        if ($changed) { [PSCustomObject]@{ Status = 'Updated'; Detail = 'Restart to finish' } }
        else { [PSCustomObject]@{ Status = 'Already set'; Detail = '' } }
    }
    catch {
        [PSCustomObject]@{ Status = 'Failed'; Detail = "$_" }
    }
}

$replies = Invoke-Command -ComputerName $targets -ScriptBlock $enableTls -ErrorAction SilentlyContinue -ErrorVariable connectionErrors

$results = foreach ($target in $targets) {
    $reply = $replies | Where-Object { $_.PSComputerName -eq $target } | Select-Object -First 1
    if ($reply) {
        [PSCustomObject]@{ Server = $target; Status = $reply.Status; Detail = $reply.Detail }
    }
    else {
        $problem = $connectionErrors | Where-Object { "$($_.TargetObject)" -eq $target -or "$($_.OriginInfo.PSComputerName)" -eq $target } | Select-Object -First 1
        $detail = if ($problem) { $problem.Exception.Message } else { 'No reply from the server' }
        [PSCustomObject]@{ Server = $target; Status = 'Failed'; Detail = $detail }
    }
}

if ($ExportFile) { $results | Export-Csv -Path $ExportFile -NoTypeInformation }
$results
