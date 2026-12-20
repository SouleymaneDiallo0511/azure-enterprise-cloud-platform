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
├── bootstrap/           # Remote state storage account & OIDC setup
├── diagrams/            # Architecture diagram & verification screenshots
├── docs/
│   ├── adr/             # Architecture Decision Records
│   └── runbooks/        # Incident troubleshooting & cleanup procedures
├── environments/dev/    # Dev environment configuration
├── modules/             # Reusable Terraform modules (networking, security, compute, monitoring)
├── README.md            # English documentation
└── README.fr.md         # French documentation
