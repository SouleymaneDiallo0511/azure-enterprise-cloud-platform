**[English](./README.md) | [Français](./README.fr.md)**

# Enterprise Azure Cloud Platform — Terraform & GitHub Actions

An enterprise-inspired, low-cost Azure Landing Zone and GitOps CI/CD platform built with Terraform and GitHub Actions. This repository demonstrates production-grade cloud architecture, security, automation, and cost governance on a personal Azure Pay-As-You-Go subscription.

## Project Objective
- **Problem Solved**: Many cloud portfolios stop at basic virtual machines deployed manually. Real-world enterprise environments require modular Infrastructure as Code (IaC), Zero Trust networking, passwordless CI/CD authentication, automated security scanning, observability, and strict cost control.
- **Approach**: Build an enterprise-grade Hub-and-Spoke platform using Azure Container Apps (scale-to-zero), Private Endpoints, Managed Identities, and OIDC authentication—while keeping running costs minimal by excluding always-on expensive appliances (such as Azure Firewall or VPN Gateway) and tearing down ephemeral lab resources after testing.

## Architecture
- **Hub-and-Spoke Networking (`rg-azent-network-dev`)**: `vnet-azent-hub-dev`, `vnet-azent-spoke-dev`, bidirectional peering, subnet segmentation, and `nsg-azent-spoke-aca-dev`.
- **Zero Trust Security & Governance (`rg-azent-security-dev`)**: User-assigned managed identity (`id-azent-workload-dev`), RBAC-enabled Key Vault (`kv-azent-dev-z0noo`) with public network access disabled and purge protection enabled, plus subscription-level Azure Policies (allowed locations and mandatory tags).
- **Private Connectivity & DNS (`rg-azent-pe-dev`)**: Private endpoints (`pe-azent-dev-kv`, `pe-azent-dev-blob`) and private DNS zones (`privatelink.vaultcore.azure.net`, `privatelink.blob.core.windows.net`) linked to Hub and Spoke VNets.
- **Containerized Compute (`rg-azent-compute-dev`)**: Container Apps Environment and `ca-azent-web-dev` running in `Single` revision mode on port `8080` with `/healthz` liveness and readiness probes, pulling commit-SHA-tagged images from `ghcr.io/souleymanediallo0511/azent-web`.

![Architecture](./diagrams/architecture.png)

## Technologies Used
| Category | Technology | Role in This Project |
| :--- | :--- | :--- |
| Cloud Provider | Microsoft Azure | Hub-and-Spoke networking, governance, compute, storage, and monitoring |
| Infrastructure as Code | Terraform | Modular infrastructure provisioning with remote state and blob lease locking |
| CI/CD Automation | GitHub Actions | Automated linting, security scanning, plan, manual approval, apply, and drift detection |
| Authentication | OpenID Connect (OIDC) & Microsoft Entra ID | Passwordless, short-lived federated auth with immutable GitHub org/repo IDs |
| Containers | Docker, GHCR & Azure Container Apps | Containerized web workload with scale-to-zero (`min_replicas = 0`) |
| Security & Secrets | Azure Key Vault, RBAC, Azure Policy & Managed Identities | Least-privilege access, secret management, compliance tagging, and Private Endpoints |
| Observability | Azure Monitor, Log Analytics & Application Insights | Centralized logs, metrics, distributed tracing, and automated alerts |
| Code Quality & Security Scanning | `tflint`, `tfsec` & `trivy` | Static analysis and IaC/container vulnerability scanning in Pull Requests |

## Repository Structure
~~~text
azure-enterprise-cloud-platform/
├── .github/workflows/   # CI/CD pipelines (pr-scan-plan.yml, deploy-dev.yml, drift-detection.yml)
├── app/                 # Containerized web app, /healthz endpoint & Dockerfile
├── bootstrap/           # Remote state storage account, cost budget & OIDC automation script
├── diagrams/            # Architecture diagram & verification screenshots
├── docs/
│   ├── adr/             # Architecture Decision Records
│   └── runbooks/        # Incident troubleshooting & cleanup procedures
├── environments/dev/    # Dev environment configuration
├── modules/             # Reusable Terraform modules (networking, security, private-endpoints, compute, monitoring)
├── README.md            # English documentation
└── README.fr.md         # French documentation
~~~

## Foundations & Identity
- **Remote State Backend (`bootstrap/`)**: Dedicated Resource Group (`rg-azent-tfstate`), hardened Storage Account (`stazenttfstatet372q9`, Standard LRS, TLS 1.2, HTTPS only, no public access, versioning & 7-day soft-delete), and private `tfstate` container with blob lease locking.
- **Cost Guardrails**: Subscription-level monthly Azure Cost Management budget ($20, alerts at 50%/80% actual and 100% forecasted spend).
- **Passwordless Auth (OIDC)**: Microsoft Entra ID App Registration (`sp-azent-github-oidc`) with 0 client secrets and 3 federated credentials (`github-pr`, `github-main`, `github-env-dev`) configured with immutable GitHub organization (`169490459`) and repository (`1504049959`) identifiers, paired with explicit `ARM_*` environment injection in Terraform steps.
- **Architecture Decision**: Documented in [ADR 001 — Remote State & OIDC](./docs/adr/001-remote-state-and-oidc.md).

## CI/CD Workflows & Smoke Verification
- **`pr-scan-plan.yml`**: Runs `tflint`, `tfsec`, `trivy`, `terraform fmt -check -recursive`, `terraform validate`, and OIDC-authenticated `terraform plan` on pull requests targeting `main`.
- **`deploy-dev.yml`**: Builds and pushes commit-SHA-tagged images to `ghcr.io/souleymanediallo0511/azent-web`, then runs gated Terraform apply on `environments/dev` with `TF_VAR_container_image`.
- **`drift-detection.yml`**: Scheduled and manual `terraform plan -detailed-exitcode -lock=false` against `environments/dev` using OIDC.
- **Post-Deploy Verification**:
~~~powershell
az containerapp show -g rg-azent-compute-dev -n ca-azent-web-dev --query "{image:properties.template.containers[0].image,fqdn:properties.configuration.ingress.fqdn}" -o json
az containerapp revision list -g rg-azent-compute-dev -n ca-azent-web-dev -o table
$fqdn = az containerapp show -g rg-azent-compute-dev -n ca-azent-web-dev --query "properties.configuration.ingress.fqdn" -o tsv
curl.exe -i -m 30 "https://$fqdn/healthz"
~~~

## Verification Screenshots
- **Remote State Storage Account (Private container, TLS 1.2, Versioning & Soft-Delete)**:
  ![Remote State Storage Account](./diagrams/storage_account.png)
- **Microsoft Entra ID — OIDC Federated Credentials (0 static secrets)**:
  ![OIDC Federated Credentials](./diagrams/oidc-federated-credentials.png)
- **Hub-and-Spoke Networking (`rg-azent-network-dev`)**:
  ![Network Resource Group](./diagrams/rg-network-dev.png)
- **Private Endpoints & Private DNS Zones (`rg-azent-pe-dev`)**:
  ![Private Endpoints Resource Group](./diagrams/rg-pe-dev.png)
- **Zero Trust Security & Identity (`rg-azent-security-dev`)**:
  ![Security Resource Group](./diagrams/rg-security-dev.png)

## How to Deploy & Destroy
### 1. Prerequisites
- Azure CLI (`az`) authenticated against your target tenant
- Terraform `>= 1.6.0` (workflows use `1.9.8`)
- PowerShell (`pwsh`) if using the OIDC automation script
- Access to GitHub Repository Settings → Secrets and variables → Actions

### 2. Bootstrap Remote State & Cost Guardrail (Run Once)
Creates the isolated Resource Group, hardened Storage Account (TLS 1.2, HTTPS only, versioning, 7-day soft-delete), private `tfstate` container, and monthly Azure Cost Management budget.
~~~powershell
az login --tenant <TENANT_ID>
az account set --subscription <SUBSCRIPTION_ID>
cd bootstrap
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform fmt -check && terraform validate
terraform plan
terraform apply
terraform output
~~~

### 3. Configure GitHub Actions OIDC (Passwordless Auth)
You can provision the Entra ID App Registration, RBAC assignments (`Contributor` on the subscription and `Storage Blob Data Contributor` on the `tfstate` Storage Account), and 3 federated credentials (`github-pr`, `github-main`, `github-env-dev`) either by script (recommended for repeatability) or manually in the portal.

#### Option A — Automated Script (Recommended)
~~~powershell
az login --tenant <TENANT_ID>

./bootstrap/setup-oidc.ps1 `
  -SubscriptionId "<SUBSCRIPTION_ID>" `
  -TenantId "<TENANT_ID>" `
  -GitHubRepo "<GITHUB_OWNER>/<REPO_NAME>" `
  -TfstateResourceGroup "<TFSTATE_RESOURCE_GROUP_NAME>" `
  -TfstateStorageAccount "<TFSTATE_STORAGE_ACCOUNT_NAME>"
~~~

#### Option B — Manual Portal Setup
1. In Microsoft Entra ID → App registrations, create `sp-azent-github-oidc` and copy the Application (client) ID.
2. Assign `Contributor` on the subscription and `Storage Blob Data Contributor` on the `tfstate` Storage Account via Access control (IAM).
3. Under Certificates & secrets → Federated credentials, add 3 GitHub Actions credentials with 0 client secrets: `github-pr` (`pull_request`), `github-main` (`ref:refs/heads/main`), and `github-env-dev` (`environment:dev`), using immutable GitHub organization and repository IDs where required.

In both cases, add `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, and `AZURE_SUBSCRIPTION_ID` under Settings → Secrets and variables → Actions.

### 4. Cleanup
Keep `bootstrap/` active while working with remote state. Tear down environment/workload resources via their respective Terraform configurations once lab sessions finish.

## Acceptance Criteria (13/13)
- [x] Architecture documented and justified
- [x] Modular and reusable Terraform code
- [x] Remote State properly configured with locking
- [x] Hub-and-Spoke networking tested
- [x] Private Endpoints and private DNS validated
- [x] RBAC and Managed Identities tested
- [x] Containerized application running on Azure Container Apps
- [x] CI/CD pipeline operational with OIDC authentication
- [x] Security scanning integrated (`tflint`, `tfsec`, `trivy`)
- [x] Monitoring and alert rules tested
- [x] Incident scenarios documented in runbooks
- [x] Costs controlled and cleanup verified
- [x] Bilingual README (EN/FR), diagrams, and demo completed