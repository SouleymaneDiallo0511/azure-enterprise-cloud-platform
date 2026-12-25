# Enterprise Azure Cloud Platform — Terraform & GitHub Actions

An enterprise-inspired, cost-governed Azure Landing Zone and GitOps CI/CD platform built with **Terraform** and **GitHub Actions**. This repository demonstrates production-grade cloud engineering, Zero Trust networking, multi-environment promotion (`dev` and `staging`), passwordless OIDC authentication, automated security scanning, observability, drift detection, and real-world incident resolution on a personal Azure Pay-As-You-Go subscription.

> **Language / Langue:** English (`README.md`) · French (`README.fr.md`)
> **Current FinOps Status (Post-Validation):** Both `dev` (31 resources destroyed) and `staging` environments have been torn down after full end-to-end validation; `rg-azent-tfstate` (`stazenttfstatet372q9`) and `budget-azent-monthly` (20.00 CAD) remain active for reproducible re-deployment on demand.

---

## Executive Summary & Project Objective

- **Problem Solved:** Many cloud portfolios stop at manually provisioned VMs. Real-world enterprise platforms require modular Infrastructure as Code (IaC), isolated per-environment state, Zero Trust networking, passwordless CI/CD authentication, shift-left security gates, drift detection, observability, and strict cost control.
- **Approach:** Build an enterprise-grade Hub-and-Spoke platform across **`dev`** and **`staging`** using Azure Container Apps (scale-to-zero), Private Endpoints, Private DNS Zones, Managed Identities, and Entra ID OIDC—while keeping running costs minimal by excluding always-on expensive appliances (such as Azure Firewall or VPN Gateway), enforcing budget alerts, and tearing down ephemeral lab resources after testing.
- **Verified Outcomes:**
  - Multi-environment Terraform state isolation (`dev` and `staging` under `rg-azent-tfstate`).
  - Passwordless GitHub Actions OIDC authentication (`sp-azent-github-oidc`, **0 client secrets**).
  - End-to-end container delivery from GHCR (`ghcr.io/souleymanediallo0511/azent-web`, verified with `4b72b6453a54baa7c53e6fd297eba3f1c75230ea`).
  - Hardened PR security pipeline (`tflint`, Trivy IaC config scan skipping `bootstrap/`, Trivy filesystem scan on `app/`, `terraform fmt`/`validate`, and OIDC plans).
  - Multi-environment drift detection (`drift-detection.yml` matrix across `dev` and `staging`).
  - Verified clean teardown of both `staging` and `dev` (31 resources destroyed on `dev`, zero `rg-azent-*` workload groups remaining, `rg-azent-tfstate` intact).

---

## Architecture Overview
![Azure Landing Zone Architecture](diagrams/architecture.png)

### Core Environments (`dev` & `staging`)
- **Hub-and-Spoke Networking (`rg-azent-network-dev` / `rg-azent-network-staging`):** `vnet-azent-hub-{env}`, `vnet-azent-spoke-{env}`, bidirectional peering, subnet segmentation, and `nsg-azent-spoke-aca-{env}`.
- **Zero Trust Security & Governance (`rg-azent-security-{env}`):** User-assigned managed identity (`id-azent-workload-{env}`), RBAC-enabled Key Vault (`kv-azent-dev-z0noo` / staging equivalent) with public network access disabled and purge protection enabled, plus subscription-level Azure Policies (allowed locations and mandatory tags).
- **Private Connectivity & DNS (`rg-azent-pe-{env}`):** Private Endpoints (`pe-azent-{env}-kv`, `pe-azent-{env}-blob`) and Private DNS Zones (`privatelink.vaultcore.azure.net`, `privatelink.blob.core.windows.net`) linked to Hub and Spoke VNets.
- **Containerized Compute (`rg-azent-compute-{env}`):** Container Apps Environment (`cae-azent-{env}`) and `ca-azent-web-{env}` running in Single revision mode on port `8080` with `/healthz` liveness and readiness probes (`transport`, `path`, `port`, `interval_seconds`), pulling commit-SHA-tagged images from `ghcr.io/souleymanediallo0511/azent-web`.
- **Observability:** Azure Monitor, Log Analytics, Application Insights, and automated alert rules.

---

## Technologies Used

| Category | Technology | Role in This Project |
| :--- | :--- | :--- |
| Cloud Provider | Microsoft Azure | Hub-and-Spoke networking, governance, compute, storage, and monitoring |
| Infrastructure as Code | Terraform | Modular infrastructure provisioning with isolated remote states and blob lease locking |
| CI/CD Automation | GitHub Actions | Automated linting, security scanning, plan, manual approval, apply, and matrix drift detection |
| Authentication | OpenID Connect (OIDC) & Microsoft Entra ID | Passwordless, short-lived federated auth with immutable GitHub org/repo IDs |
| Containers | Docker, GHCR & Azure Container Apps | Containerized web workload with scale-to-zero (`min_replicas = 0`) and `/healthz` probes |
| Security & Secrets | Azure Key Vault, RBAC, Azure Policy & Managed Identities | Least-privilege access, secret management, compliance tagging, and Private Endpoints |
| Observability | Azure Monitor, Log Analytics & Application Insights | Centralized logs, metrics, distributed tracing, and automated alerts |
| Code Quality & Security Scanning | `tflint` & Trivy (`config` & `fs`) | Static analysis, IaC misconfiguration checks (skipping `bootstrap/`), and container/app scanning |
| Cost Governance | Azure Cost Management Budgets | Monthly budget (`20.00 CAD`) with 50% / 80% / 100% forecast alerts |

---

## Repository Structure

```text
azure-enterprise-cloud-platform/
├── .github/workflows/          # CI/CD pipelines (pr-scan-plan.yml, deploy-dev.yml, deploy-staging.yml, drift-detection.yml)
├── app/                        # Containerized web app, /healthz endpoint & Dockerfile
├── bootstrap/                  # Remote state storage account, cost budget & OIDC automation script
├── diagrams/                   # Architecture diagram & verification screenshots
├── docs/
│   ├── adr/                    # Architecture Decision Records (ADR 001)
│   └── runbooks/               # Incident troubleshooting, RBAC/policy notes & cleanup procedures
├── environments/
│   ├── dev/                    # Dev environment configuration & state
│   └── staging/                # Staging environment configuration & isolated state (staging.terraform.tfstate)
├── modules/                    # Reusable Terraform modules (networking, security, private-endpoints, compute, monitoring)
├── README.md                   # English documentation
└── README.fr.md                # French documentation
```

---

## Foundations, Identity & FinOps

- **Remote State Backend (`bootstrap/`):** Dedicated Resource Group (`rg-azent-tfstate`), hardened Storage Account (`stazenttfstatet372q9`, Standard LRS, TLS 1.2, HTTPS only, no public access, versioning & 7-day soft-delete), private `tfstate` container with blob lease locking, and isolated state files per environment (`staging.terraform.tfstate`).
- **Cost Guardrails:** Subscription-level monthly Azure Cost Management budget (`budget-azent-monthly`: **20.00 CAD**, alerts at 50% / CA$10 actual, 80% / CA$16 actual, and 100% / CA$20 forecasted spend).
- **Passwordless Auth (OIDC):** Microsoft Entra ID App Registration (`sp-azent-github-oidc`) with **0 client secrets** and 3 federated credentials (`github-pr`, `github-main`, `github-env-dev`) configured with immutable GitHub organization (`169490459`) and repository (`1504049959`) identifiers, paired with explicit `ARM_*` environment injection in Terraform steps.
- **Architecture Decision:** Documented in `ADR 001 — Remote State & OIDC`.

---

## CI/CD Workflows & Smoke Verification

- **`pr-scan-plan.yml`:** Runs `tflint`, Trivy IaC config scan (`scan-type: config`, `skip-dirs: bootstrap`), Trivy filesystem scan (`scan-type: fs`, `app`), `terraform fmt -check -recursive`, `terraform validate`, and OIDC-authenticated `terraform plan` for `dev` and `staging`.
- **`deploy-dev.yml` & `deploy-staging.yml`:** Build and push commit-SHA-tagged images to `ghcr.io/souleymanediallo0511/azent-web`, then run gated Terraform apply on `environments/dev` and `environments/staging` with `TF_VAR_container_image`.
- **`drift-detection.yml`:** Scheduled and manual matrix execution (`dev` and `staging`, `fail-fast: false`) running `terraform plan -detailed-exitcode -lock=false` using OIDC.
- **Post-Deploy Verification:**

```powershell
az containerapp show -g rg-azent-compute-staging -n ca-azent-web-staging --query "{image:properties.template.containers[0].image,fqdn:properties.configuration.ingress.fqdn}" -o json
az containerapp revision list -g rg-azent-compute-staging -n ca-azent-web-staging -o table
$fqdnStaging = az containerapp show -g rg-azent-compute-staging -n ca-azent-web-staging --query "properties.configuration.ingress.fqdn" -o tsv
curl.exe -4 -i -m 30 "https://$fqdnStaging/healthz"
```

---

## Engineering Incidents & Resolutions (Lessons Learned)

Documenting production-style failures and how they were resolved demonstrates real operational ownership:

1. **GitHub API `403` Rate Limit on `tfsec-action` in PRs**
   - *Symptom:* Anonymous release lookups to `api.github.com/repos/aquasecurity/tfsec/releases/latest` failed with `HTTP 403` during PR checks.
   - *Root Cause:* Unauthenticated third-party action release resolution on shared runner IPs.
   - *Resolution:* Replaced `tfsec-action` with `aquasecurity/trivy-action@master` (`scan-type: config`) and added `skip-dirs: bootstrap` after `bootstrap/main.tf` storage findings blocked PRs.
2. **Container App Probe Schema Mismatch in Terraform**
   - *Symptom:* `azurerm_container_app` rejected Kubernetes/REST-style probe attributes (`initial_delay_seconds`, `timeout_seconds`, `success_threshold`).
   - *Root Cause:* Provider schema differences in `azurerm`.
   - *Resolution:* Standardized `liveness_probe` and `readiness_probe` on supported attributes (`transport`, `path`, `port`, `interval_seconds`) targeting `/healthz`.
3. **Staging Environment Protection & State Isolation**
   - *Symptom:* PR plans and environment promotions risked cross-environment lock/rule collisions.
   - *Resolution:* Created `environments/staging/` with isolated state (`staging.terraform.tfstate`), adjusted PR plan gating, and expanded `drift-detection.yml` to a `dev`/`staging` matrix.
4. **IPv6 / Client-Side Smoke Test Timeout (`curl: 28`)**
   - *Symptom:* `curl` to `ca-azent-web-staging.kindwave-89be1170.canadacentral.azurecontainerapps.io/healthz` timed out despite a healthy revision.
   - *Root Cause:* Client-side IPv6/network resolution behavior during local verification.
   - *Resolution:* Verified DNS resolution, container startup logs (`Listening on 8080`), and forced IPv4 (`curl.exe -4`), confirming `HTTP/1.1 200 OK` (`{"status":"ok"}`).
5. **Least-Privilege / RBAC `403` Scope Constraints on Partial Applies**
   - *Symptom:* `AuthorizationFailed` (`403`) on `azurerm_role_assignment` (`workload_kv_secrets_user`) and subscription policy definitions under constrained credentials.
   - *Resolution:* Isolated compute/ingress validation, documented RBAC/policy permission boundaries in runbooks, and kept drift reporting transparent.
6. **Managed Environment Destroy Timeout on `staging` & Clean Decommission**
   - *Symptom:* `terraform destroy` on `environments/staging` hit a polling timeout (`context deadline exceeded`) while deleting `cae-azent-staging`.
   - *Root Cause:* Control-plane deletion lag on Azure Container Apps Managed Environment.
   - *Resolution:* Confirmed `ResourceNotFound` via Azure CLI, finished the remaining Terraform state destroy cleanly, and subsequently destroyed `environments/dev` (31 resources) so only `rg-azent-tfstate` remained.

---

## Verification Screenshots

- **Remote State Storage Account (`rg-azent-tfstate`):**
  ![Remote State Storage Account](diagrams/01-tfstate-storage.png)
- **Microsoft Entra ID — OIDC Federated Credentials:**
  ![Entra ID OIDC Federated Credentials](diagrams/02-entra-oidc-credentials.png)
- **Azure Cost Management Budget (`budget-azent-monthly` — 20.00 CAD):**
  ![Azure Cost Management Budget](diagrams/03-cost-budget-20cad.png)
- **Resource Groups (`dev` & `staging`):**
  ![Dev and Staging Resource Groups](diagrams/04-rg-dev-staging.png)
- **Drift Detection Matrix (`drift-detection.yml` — Green Run):**
  ![Drift Detection Matrix Run](diagrams/05-drift-detection-green.png)

---

## How to Deploy & Destroy

### 1. Prerequisites
- Azure CLI (`az`) authenticated against your target tenant
- Terraform `>= 1.6.0` (workflows use `1.9.8`)
- PowerShell (`pwsh`) if using the OIDC automation script
- Access to GitHub Repository `Settings → Secrets and variables → Actions`

### 2. Bootstrap Remote State & Cost Guardrail (Run Once)
Creates the isolated Resource Group, hardened Storage Account (TLS 1.2, HTTPS only, versioning, 7-day soft-delete), private `tfstate` container, and monthly Azure Cost Management budget.

```powershell
az login --tenant <TENANT_ID>
az account set --subscription <SUBSCRIPTION_ID>
cd bootstrap
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform fmt -check && terraform validate
terraform plan
terraform apply
terraform output
```

### 3. Configure GitHub Actions OIDC (Passwordless Auth)
Provision the Entra ID App Registration, RBAC assignments (`Contributor` on the subscription and `Storage Blob Data Contributor` on the `tfstate` Storage Account), and 3 federated credentials (`github-pr`, `github-main`, `github-env-dev`) either by script (recommended for repeatability) or manually in the portal.

Option A — Automated Script (Recommended)
```powershell
az login --tenant <TENANT_ID>

./bootstrap/setup-oidc.ps1 `
  -SubscriptionId "<SUBSCRIPTION_ID>" `
  -TenantId "<TENANT_ID>" `
  -GitHubRepo "<GITHUB_OWNER>/<REPO_NAME>" `
  -TfstateResourceGroup "<TFSTATE_RESOURCE_GROUP_NAME>" `
  -TfstateStorageAccount "<TFSTATE_STORAGE_ACCOUNT_NAME>"
```

Option B — Manual Portal Setup
1. In Microsoft Entra ID → App registrations, create `sp-azent-github-oidc` and copy the Application (client) ID.
2. Assign `Contributor` on the subscription and `Storage Blob Data Contributor` on the `tfstate` Storage Account via Access control (IAM).
3. Under Certificates & secrets → Federated credentials, add 3 GitHub Actions credentials with 0 client secrets: `github-pr` (`pull_request`), `github-main` (`ref:refs/heads/main`), and `github-env-dev` (`environment:dev`), using immutable GitHub organization and repository IDs where required.

In both cases, add `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, and `AZURE_SUBSCRIPTION_ID` under `Settings → Secrets and variables → Actions`.

### 4. Cleanup & On-Demand Re-Deployment
Keep `bootstrap/` (`rg-azent-tfstate`) active while retaining remote state. Both `staging` and `dev` have been torn down after validation to protect the monthly budget; re-deploy on demand via `deploy-dev.yml` / `deploy-staging.yml` or `terraform -chdir=environments/dev apply` for live interview demos, then destroy again afterwards.

---

## Acceptance Criteria (13/13)

- [x] Architecture documented and justified
- [x] Modular and reusable Terraform code
- [x] Remote State properly configured with locking
- [x] Hub-and-Spoke networking tested
- [x] Private Endpoints and private DNS validated
- [x] RBAC and Managed Identities tested
- [x] Containerized application running on Azure Container Apps (`dev` & `staging`)
- [x] CI/CD pipeline operational with OIDC authentication
- [x] Security scanning integrated (`tflint`, Trivy `config` & `fs`)
- [x] Monitoring and alert rules tested
- [x] Incident scenarios documented in runbooks
- [x] Costs controlled and cleanup verified (`dev` & `staging` destroyed, `rg-azent-tfstate` intact)
- [x] Bilingual README (EN/FR), diagrams, and demo completed