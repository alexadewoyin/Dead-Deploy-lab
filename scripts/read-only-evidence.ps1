<#
.SYNOPSIS
    Read-only evidence collection for the Operation Dead Deploy investigation.
.DESCRIPTION
    Reproduces the portal investigation with the Az PowerShell module: naming-convention scan,
    tag read, deployment history, and policy assignment effect. Makes NO changes (Reader is enough).
.PARAMETER SubscriptionId
    Target subscription. Never hardcode it in a committed copy.
.EXAMPLE
    ./read-only-evidence.ps1 -SubscriptionId <sub-id>
.NOTES
    Requires: Az.Accounts, Az.Resources. Permissions: Reader on the subscription.
#>
[CmdletBinding()]
param([Parameter(Mandatory)][string]$SubscriptionId)

Set-AzContext -Subscription $SubscriptionId | Out-Null

# 1. Naming scan: RGs that don't start with rg-
Get-AzResourceGroup | Where-Object ResourceGroupName -notlike 'rg-*' |
    Select-Object ResourceGroupName, Location, Tags

# 2. Tags on everything in a given RG
function Get-RgTags([string]$Rg) {
    Get-AzResource -ResourceGroupName $Rg | Select-Object Name, ResourceType, Tags
}

# 3. Deployment history for an RG
function Get-RgDeployments([string]$Rg) {
    Get-AzResourceGroupDeployment -ResourceGroupName $Rg |
        Select-Object DeploymentName, Timestamp, ProvisioningState, Parameters
}

# 4. Policy assignments at an RG scope and their effect parameter
function Get-RgPolicyEffects([string]$Rg) {
    $scope = (Get-AzResourceGroup -Name $Rg).ResourceId
    Get-AzPolicyAssignment -Scope $scope -IncludeDescendent |
        Select-Object Name, DisplayName, Description, Parameter
}
