<#
.SYNOPSIS
    Uninstalls every Az PowerShell module in parallel with a PowerShell workflow.

.DESCRIPTION
    Use this script when the Az cmdlets stop working properly. The workflow removes the modules in parallel,
    then runs a second time to catch anything left behind.

.EXAMPLE
    .\workflowCleanUpPoSH.ps1

.NOTES
    Author: Shannon Eldridge-Kuehn
    Created: 2018-03-02
    Date:   2019-05-18
    Requirements:
        - Windows PowerShell 5.1, since PowerShell 6 dropped support for workflows
        - Run as administrator
#>

<#
© 2018 Microsoft Corporation. 
All rights reserved. Sample scripts/code provided herein are not supported under any Microsoft standard support program or 
service. The sample scripts/code are provided AS IS without warranty of any kind. Microsoft disclaims all implied warranties 
including, without limitation, any implied warranties of merchantability or of fitness for a particular purpose. The entire 
risk arising out of the use or performance of the sample scripts and documentation remains with you. In no event shall 
Microsoft, its authors, or anyone else involved in the creation, production, or delivery of the scripts be liable for any 
damages whatsoever (including, without limitation, damages for loss of business profits, business interruption, loss of 
business information, or other pecuniary loss) arising out of the use of or inability to use the sample scripts or 
documentation, even if Microsoft has been advised of the possibility of such damages.
#>

#If AzureRM or Az PoSH cmdlets stop working properly, use the following script to remove all modules and then re-install fresh.
workflow Uninstall-AzureModules
{
    $Modules = (Get-Module -ListAvailable Az*).Name |Get-Unique
    ForEach -parallel ($Module in $Modules)
    { 
        Write-Output ("Uninstalling: $Module")
        Uninstall-Module $Module -Force
    }
}
Uninstall-AzureModules
Uninstall-AzureModules   #second invocation to truly remove everything
