**[English](./README.md) | [Français](./README.fr.md)**

# Enterprise Azure Cloud Platform — Terraform & GitHub Actions

An enterprise-inspired, **low-cost** Azure Landing Zone and GitOps CI/CD platform built with **Terraform** and **GitHub Actions**. This repository demonstrates production-grade cloud architecture, security, automation, and cost governance on a personal Azure Pay-As-You-Go subscription.

## Project Objective

* **Problem Solved:** Many cloud portfolios stop at basic virtual machines deployed manually. Real-world enterprise environments require modular Infrastructure as Code (IaC), Zero Trust networking, passwordless CI/CD authentication, automated security scanning, observability, and strict cost control.
* **Approach:** Build an enterprise-grade Hub-and-Spoke platform using **Azure Container Apps** (scale-to-zero), **Private Endpoints**, **Managed Identities**, and **OIDC** authentication—while keeping running costs minimal by excluding always-on expensive appliances (such as Azure Firewall or VPN Gateway) and tearing down ephemeral lab resources after testing.

## Architecture

![Architecture](./diagrams/architecture.png)

## Technologies Used

| Category | Technology | Role in This Project |
| :--- | :--- | :--- |
| **Cloud Provider** | Microsoft Azure | Hub-and-Spoke networking, governance, compute, storage, and monitoring |
| **Infrastructure as Code** | Terraform | Modular infrastructure provisioning with remote state and blob lease locking |
| **CI/CD Automation** | GitHub Actions | Automated linting, security scanning, `plan`, manual approval, `apply`, and drift detection |
| **Authentication** | OpenID Connect (OIDC) & Microsoft Entra ID | Passwordless, short-lived federated auth between GitHub Actions and Azure |
| **Containers** | Docker & Azure Container Apps | Containerized web workload with scale-to-zero (`min_replicas = 0`) |
| **Security & Secrets** | Azure Key Vault, RBAC, Azure Policy & Managed Identities | Least-privilege access, secret management, compliance tagging, and Private Endpoints |
| **Observability** | Azure Monitor, Log Analytics & Application Insights | Centralized logs, metrics, distributed tracing, and automated alerts |
| **Code Quality & Security Scanning** | `tflint`, `tfsec` & `trivy` | Static analysis and IaC/container vulnerability scanning in Pull Requests |

## Repository Structure

```text
azure-enterprise-cloud-platform/
├── .github/workflows/   # CI/CD pipelines (PR plan/scan, deploy, drift detection)
├── app/                 # Containerized web app & Dockerfile
├── bootstrap/           # Remote state storage account, cost budget & OIDC automation script
├── diagrams/            # Architecture diagram & verification screenshots
├── docs/
│   ├── adr/             # Architecture Decision Records
│   └── runbooks/        # Incident troubleshooting & cleanup procedures
├── environments/dev/    # Dev environment configuration
├── modules/             # Reusable Terraform modules (networking, security, compute, monitoring)
├── README.md            # English documentation
└── README.fr.md         # French documentation
```

## Foundations & Identity

* **Remote State Backend (`bootstrap/`):** Dedicated Resource Group (`rg-azent-tfstate`), hardened Storage Account (`Standard LRS`, TLS 1.2, HTTPS only, no public access, versioning & 7-day soft-delete), and private `tfstate` container with blob lease locking.
* **Cost Guardrails:** Subscription-level monthly Azure Cost Management budget (`$20`, alerts at 50%/80% actual and 100% forecasted spend).
* **Passwordless Auth (OIDC):** Microsoft Entra ID App Registration (`sp-azent-github-oidc`) with **0 client secrets** and **3 federated credentials** (`github-pr`, `github-main`, `github-env-dev`), paired with `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, and `AZURE_SUBSCRIPTION_ID` in GitHub repository secrets.
* **Architecture Decision:** Documented in [ADR 001 — Remote State & OIDC](./docs/adr/001-remote-state-and-oidc.md).

### Verification Screenshots

* **Remote State Storage Account (Private container, TLS 1.2, Versioning & Soft-Delete):**

![Remote State Storage Account](./diagrams/storage_account.png)

* **Microsoft Entra ID — OIDC Federated Credentials (0 static secrets):**

![OIDC Federated Credentials](./diagrams/oidc-federated-credentials.png)

## How to Deploy & Destroy

### 1. Prerequisites
* Azure CLI (`az`) authenticated against your target tenant
* Terraform `>= 1.6.0`
* PowerShell (`pwsh`) if using the OIDC automation script
* Access to GitHub Repository **Settings → Secrets and variables → Actions**

### 2. Bootstrap Remote State & Cost Guardrail (Run Once)
Creates the isolated Resource Group, hardened Storage Account (TLS 1.2, HTTPS only, versioning, 7-day soft-delete), private `tfstate` container, and monthly Azure Cost Management budget.

```bash
az login --tenant <TENANT_ID>
az account set --subscription <SUBSCRIPTION_ID>

cd bootstrap
cp terraform.tfvars.example terraform.tfvars   # Update alert_email and budget_start_date
terraform init
terraform fmt -check && terraform validate
terraform plan
terraform apply
terraform output                               # Save outputs for backend & OIDC setup
```

### 3. Configure GitHub Actions OIDC (Passwordless Auth)
You can provision the Entra ID App Registration, RBAC assignments (`Contributor` on the subscription and `Storage Blob Data Contributor` on the `tfstate` Storage Account), and **3 federated credentials** (`github-pr`, `github-main`, `github-env-dev`) either **by script** (recommended for repeatability) or **manually in the portal**.

#### Option A — Automated Script (Recommended)
```powershell
az login --tenant <TENANT_ID>

./bootstrap/setup-oidc.ps1 `
  -SubscriptionId "<SUBSCRIPTION_ID>" `
  -TenantId "<TENANT_ID>" `
  -GitHubRepo "<GITHUB_OWNER>/<REPO_NAME>" `
  -TfstateResourceGroup "<TFSTATE_RESOURCE_GROUP_NAME>" `
  -TfstateStorageAccount "<TFSTATE_STORAGE_ACCOUNT_NAME>"
```

#### Option B — Manual Portal Setup
1. In **Microsoft Entra ID → App registrations**, create `sp-azent-github-oidc` and copy the Application (client) ID.
2. Assign **Contributor** on the subscription and **Storage Blob Data Contributor** on the `tfstate` Storage Account via **Access control (IAM)**.
3. Under **Certificates & secrets → Federated credentials**, add 3 GitHub Actions credentials with **0 client secrets**: `github-pr` (`pull_request`), `github-main` (`ref:refs/heads/main`), and `github-env-dev` (`environment:dev`).

In both cases, add `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, and `AZURE_SUBSCRIPTION_ID` under **Settings → Secrets and variables → Actions**.

### 4. Cleanup
Keep `bootstrap/` active while working with remote state. Tear down environment/workload resources via their respective Terraform configurations once lab sessions finish.

## Acceptance Criteria (1/13)

- [ ] Architecture documented and justified
- [ ] Modular and reusable Terraform code
- [x] Remote State properly configured with locking
- [ ] Hub-and-Spoke networking tested
- [ ] Private Endpoints and DNS privé/private DNS validated
- [ ] RBAC and Managed Identities tested
- [ ] Containerized application running on Azure Container Apps
- [ ] CI/CD pipeline operational with OIDC authentication
- [ ] Security scanning integrated (`tflint`, `tfsec`, `trivy`)
- [ ] Monitoring and alert rules tested
- [ ] Incident scenarios documented in runbooks
- [ ] Costs controlled and cleanup verified
- [ ] Bilingual README (EN/FR), diagrams, and demo completed