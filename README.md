**[English](./README.md) | [Français](./README.fr.md)**

# Enterprise Azure Cloud Platform — Terraform & GitHub Actions

An enterprise-inspired, **low-cost** Azure Landing Zone and GitOps CI/CD platform built with **Terraform** and **GitHub Actions**. This repository demonstrates production-grade cloud architecture, security, automation, and cost governance on a personal Azure Pay-As-You-Go subscription.

## Project Objective

* **Problem Solved:** Many cloud portfolios stop at basic virtual machines deployed manually. Real-world enterprise environments require modular Infrastructure as Code (IaC), Zero Trust networking, passwordless CI/CD authentication, automated security scanning, observability, and strict cost control.
* **Approach:** Build an enterprise-grade Hub-and-Spoke platform using **Azure Container Apps** (scale-to-zero), **Private Endpoints**, **Managed Identities**, and **OIDC** authentication—while keeping running costs near **$0** by excluding always-on expensive appliances (such as Azure Firewall or VPN Gateway) and tearing down resources after each lab session.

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
├── bootstrap/           # Remote state storage account & monthly cost budget
├── diagrams/            # Architecture diagram & verification screenshots
├── docs/
│   ├── adr/             # Architecture Decision Records
│   └── runbooks/        # Incident troubleshooting & cleanup procedures
├── environments/dev/    # Dev environment configuration
├── modules/             # Reusable Terraform modules (networking, security, compute, monitoring)
├── README.md            # English documentation
└── README.fr.md         # French documentation
```

## Week 1 Progress — Foundations & Identity

* **Remote State Backend (`bootstrap/`):** Deployed a dedicated Resource Group (`rg-azent-tfstate`), a hardened Storage Account (`Standard LRS`, TLS 1.2, HTTPS only, no public access, versioning & 7-day soft-delete), and a private `tfstate` container with blob lease locking.
* **Cost Guardrails:** Configured a subscription-level monthly Azure Cost Management budget (`$20`, alerts at 50%/80% actual and 100% forecasted spend).
* **Passwordless Auth (OIDC):** Configured Microsoft Entra ID App Registration (`sp-azent-github-oidc`) with **0 client secrets** and **3 federated credentials** (`github-pr`, `github-main`, `github-env-dev`). Stored `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, and `AZURE_SUBSCRIPTION_ID` as GitHub repository secrets.
* **Architecture Decision:** Documented in [ADR 001 — Remote State & OIDC](./docs/adr/001-remote-state-and-oidc.md).

### Verification Screenshots

* **Remote State Storage Account (Private container, TLS 1.2, Versioning & Soft-Delete):**

![Remote State Storage Account](./diagrams/storage_account.png)

* **Microsoft Entra ID — OIDC Federated Credentials (0 static secrets):**

![OIDC Federated Credentials](./diagrams/oidc-federated-credentials.png)

## Architecture Details

> _To be completed in Week 2 (Hub-and-Spoke VNets, subnets, NSGs, VNet Peering, Private Endpoints, and Private DNS Zones)._

## Cost Optimization

> _To be completed across Weeks 1–3 (Pay-As-You-Go cost budget alerts, excluded high-cost resources, scale-to-zero Container Apps, and ephemeral Bastion)._

## CI/CD Pipeline

> _To be completed in Week 4 (Pull Request checks, security scanning, manual approval gate, OIDC deployment, and scheduled drift detection)._

## How to Deploy & Destroy

### 1. Prerequisites
* Azure CLI (`az`) authenticated against your target tenant
* Terraform `>= 1.6.0`
* Access to GitHub Repository **Settings → Secrets and variables → Actions**

### 2. Bootstrap Remote State & Cost Guardrail (Run Once)
This step creates the isolated Resource Group, hardened Storage Account (TLS 1.2, HTTPS only, versioning, 7-day soft-delete), private `tfstate` container, and monthly Azure Cost Management budget.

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
Instead of storing static client secrets, create a Microsoft Entra ID App Registration with federated credentials for `pull_request`, `main`, and the `dev` environment:

```bash
# Create App Registration & Service Principal
APP_ID=$(az ad app create --display-name sp-azent-github-oidc --query appId -o tsv)
az ad sp create --id $APP_ID

# Assign least-privilege RBAC roles
az role assignment create --assignee $APP_ID --role "Contributor" --scope "/subscriptions/<SUBSCRIPTION_ID>"
az role assignment create --assignee $APP_ID --role "Storage Blob Data Contributor" \
  --scope "/subscriptions/<SUBSCRIPTION_ID>/resourceGroups/<TFSTATE_RG>/providers/Microsoft.Storage/storageAccounts/<TFSTATE_STORAGE_ACCOUNT>"
```

Then add `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, and `AZURE_SUBSCRIPTION_ID` under **Settings → Secrets and variables → Actions**.

### 4. Cleanup
> _Workload `terraform destroy` commands will be added starting in Week 2. Keep `bootstrap/` active while working on environments._

## Acceptance Criteria (1/13)

- [ ] Architecture documented and justified
- [ ] Modular and reusable Terraform code
- [x] Remote State properly configured with locking
- [ ] Hub-and-Spoke networking tested
- [ ] Private Endpoints and Private DNS validated
- [ ] RBAC and Managed Identities tested
- [ ] Containerized application running on Azure Container Apps
- [ ] CI/CD pipeline operational with OIDC authentication
- [ ] Security scanning integrated (`tflint`, `tfsec`, `trivy`)
- [ ] Monitoring and alert rules tested
- [ ] Incident scenarios documented in runbooks
- [ ] Costs controlled and cleanup verified
- [ ] Bilingual README (EN/FR), diagrams, and demo completed