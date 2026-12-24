<#
.SYNOPSIS
    Deploys an ARM template to an Azure resource group.

.DESCRIPTION
    Creates the resource group, deploys the template with its parameter file, then submits the same
    deployment again as a background job to show how to check job status.

.PARAMETER location
    The Azure region for the resource group.

.PARAMETER rgName
    The name of the resource group to create or update.

.PARAMETER resDeplName
    The name to give the deployment.

.PARAMETER tmplPath
    The folder that holds the template. Required, though the script does not use the value yet.

.PARAMETER tmplFile
    The template file name. Required, though the script does not use the value yet.

.PARAMETER tmpl
    The full path to the template file.

.PARAMETER paramPath
    The folder that holds the parameter file. Required, though the script does not use the value yet.

.PARAMETER paramFile
    The parameter file name. Required, though the script does not use the value yet.

.PARAMETER params
    The full path to the parameter file.

.EXAMPLE
    .\deplArmTmpl.ps1 -location "eastus" -rgName "rg-demo" -resDeplName "demo-deployment" `
                      -tmplPath "C:\Templates" -tmplFile "azuredeploy.json" `
                      -tmpl "C:\Templates\azuredeploy.json" `
                      -paramPath "C:\Templates" -paramFile "azuredeploy.parameters.json" `
                      -params "C:\Templates\azuredeploy.parameters.json"

.NOTES
    Author: Shannon Eldridge-Kuehn
    Date:   2021-07-05
    Requirements:
        - Az PowerShell module
        - Contributor or Owner rights on the target subscription
#>

[CmdletBinding()]
    param(
    [Parameter(Mandatory=$true)]
    [string]$location,
    [Parameter(Mandatory=$true)]
    [string]$rgName,
    [Parameter(Mandatory=$true)]
    [string]$resDeplName,
    [Parameter(Mandatory=$true)]
    [string]$tmplPath,
    [Parameter(Mandatory=$true)]
    [string]$tmplFile,
    [Parameter(Mandatory=$true)]
    [string]$tmpl,
    [Parameter(Mandatory=$true)]
    [string]$paramPath,
    [Parameter(Mandatory=$true)]
    [string]$paramFile,
    [Parameter(Mandatory=$true)]
    [string]$params
    )
    
New-AzResourceGroup `
    -Name $rgName `
    -Location $location `
    -Verbose -Force

New-AzResourceGroupDeployment `
    -Name $resDeplName `
    -ResourceGroupName $rgName `
    -TemplateFile $tmpl `
    -TemplateParameterFile $params

# Submit template as a job via PowerShell:
$job = New-AzResourceGroupDeployment `
    -Name $resDeplName `
    -ResourceGroupName $rgName `
    -TemplateFile $templ `
    -TemplateParameterFile $params -AsJob

# Check status of the job
$job.StatusMessage
