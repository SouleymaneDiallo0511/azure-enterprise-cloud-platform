# ==============================================================================
# FILE / FICHIER : bootstrap/setup-oidc.ps1
# EN: Automates Microsoft Entra ID App Registration, least-privilege RBAC, and
#     GitHub Actions OIDC federated credentials (0 static secrets).
# FR: Automatise la création de l'App Registration Entra ID, les rôles RBAC au
#     moindre privilège et les federated credentials OIDC pour GitHub Actions.
# ==============================================================================

param (
    [Parameter(Mandatory = $true)]
    [string]$SubscriptionId,

    [Parameter(Mandatory = $true)]
    [string]$TenantId,

    [Parameter(Mandatory = $true)]
    [string]$GitHubRepo,

    [Parameter(Mandatory = $true)]
    [string]$TfstateResourceGroup,

    [Parameter(Mandatory = $true)]
    [string]$TfstateStorageAccount,

    [string]$AppName = "sp-azent-github-oidc"
)

$ErrorActionPreference = "Stop"

az account set --subscription $SubscriptionId

$AppId = az ad app create --display-name $AppName --query appId -o tsv
az ad sp create --id $AppId | Out-Null

az role assignment create `
    --assignee $AppId `
    --role "Contributor" `
    --scope "/subscriptions/$SubscriptionId" | Out-Null

az role assignment create `
    --assignee $AppId `
    --role "Storage Blob Data Contributor" `
    --scope "/subscriptions/$SubscriptionId/resourceGroups/$TfstateResourceGroup/providers/Microsoft.Storage/storageAccounts/$TfstateStorageAccount" | Out-Null

# EN: Federated credentials restrict OIDC token exchange to PRs, main, and the dev environment.
# FR: Les federated credentials limitent l'échange de jeton OIDC aux PR, à main et à l'env dev.

$Credentials = @(
    @{
        name        = "github-pr"
        subject     = "repo:${GitHubRepo}:pull_request"
        description = "GitHub Actions OIDC for Pull Requests"
    },
    @{
        name        = "github-main"
        subject     = "repo:${GitHubRepo}:ref:refs/heads/main"
        description = "GitHub Actions OIDC for main branch"
    },
    @{
        name        = "github-env-dev"
        subject     = "repo:${GitHubRepo}:environment:dev"
        description = "GitHub Actions OIDC for dev environment"
    }
)

foreach ($Cred in $Credentials) {
    $JsonPath = Join-Path $env:TEMP "$($Cred.name).json"
    @{
        name        = $Cred.name
        issuer      = "https://token.actions.githubusercontent.com"
        subject     = $Cred.subject
        description = $Cred.description
        audiences   = @("api://AzureADTokenExchange")
    } | ConvertTo-Json | Set-Content -Path $JsonPath

    az ad app federated-credential create --id $AppId --parameters $JsonPath | Out-Null
    Remove-Item $JsonPath -Force
}

Write-Host "`nAdd these secrets in GitHub (Settings -> Secrets and variables -> Actions):"
Write-Host "AZURE_CLIENT_ID       = $AppId"
Write-Host "AZURE_TENANT_ID       = $TenantId"
Write-Host "AZURE_SUBSCRIPTION_ID = $SubscriptionId"