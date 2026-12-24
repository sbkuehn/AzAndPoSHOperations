<#
.SYNOPSIS
    Exports the software installed on the local machine to a CSV file.

.DESCRIPTION
    Reads the 64-bit uninstall registry key, then writes the name, version, publisher, and install date
    of each application to C:\<computer name>.csv. An existing file with that name is replaced.
    32-bit applications listed under WOW6432Node are not included.

.EXAMPLE
    .\getAllInstalledSoftware.ps1

.NOTES
    Author: Shannon Eldridge-Kuehn
    Date:   2021-09-14
    Requirements:
        - Run as administrator
#>

$computerName = Get-WMIObject Win32_ComputerSystem | Select-Object -ExpandProperty name;
 
$outputFile = "C:\$computerName.csv";
if (Test-Path $outputFile) { Remove-Item $outputFile; }
Add-Content $outputFile "DisplayName, DisplayVersion, Publisher, InstallDate"

$applications = Get-ItemProperty "HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*";
 
foreach ($application in $applications)
{
    $displayName = $application.DisplayName;
    $displayVersion = $application.DisplayVersion;
    $publisher = $application.Publisher;
    $installDate = $application.InstallDate;
 
    if ($displayName -ne $null -or $displayVersion -ne $null -or $publisher -ne $null -or $installDate -ne $null)
    {
        Add-Content $outputFile "$displayName, $displayVersion, $publisher, $installDate";
    }
}
