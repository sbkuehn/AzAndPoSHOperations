<#
.SYNOPSIS
    Turns on TLS 1.2 for the local Windows machine.

.DESCRIPTION
    Sets the registry values that make 32-bit and 64-bit .NET Framework apps use strong cryptography.
    The Schannel values that turn on TLS 1.2 for client and server are set too.
    Anything else stored in those registry keys is left alone.
    Restart the machine afterward for the changes to take effect.

.EXAMPLE
    .\enforce-tls-1-2.ps1

.NOTES
    Author:  Shannon Eldridge-Kuehn
    Date:    2021-09-01
    Updated: 2027-01-01
    Requirements:
        - Run as administrator
    Versions before 2027 emptied the registry keys before writing to them, which removed any other values
    those keys held.

.LINK
    https://learn.microsoft.com/entra/identity/hybrid/connect/reference-connect-tls-enforcement
#>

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

foreach ($setting in $settings) {
    # Create the key only when it's missing. New-Item -Force empties a key that already exists.
    if (-not (Test-Path $setting.Path)) { New-Item $setting.Path -Force | Out-Null }
    New-ItemProperty -Path $setting.Path -Name $setting.Name -Value $setting.Value -PropertyType DWord -Force | Out-Null
}

Write-Host 'TLS 1.2 has been enabled. Restart this machine for the changes to take effect.'
