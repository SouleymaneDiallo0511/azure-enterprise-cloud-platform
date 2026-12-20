### 2. `README.fr.md` (version française)

```markdown
**[English](./README.md) | [Français](./README.fr.md)**

# Enterprise Azure Cloud Platform — Terraform & GitHub Actions

Une Landing Zone Azure d'inspiration entreprise et **à faible coût** avec pipeline GitOps CI/CD, construite avec **Terraform** et **GitHub Actions**. Ce dépôt démontre une architecture cloud de niveau production, sécurisée, automatisée et gouvernée en termes de coûts sur un abonnement personnel Azure Pay-As-You-Go.

## Objectif du projet

* **Problème résolu :** Beaucoup de portfolios cloud se limitent à des machines virtuelles déployées manuellement. En entreprise, on attend de l'Infrastructure as Code (IaC) modulaire, du réseau Zero Trust, une authentification CI/CD sans secrets statiques, du scan de sécurité automatisé, de l'observabilité et une maîtrise stricte des coûts.
* **Approche :** Construire une plateforme Hub-and-Spoke de niveau entreprise avec **Azure Container Apps** (scale-to-zero), des **Private Endpoints**, des **Managed Identities** et **OIDC**, tout en maintenant les coûts proches de **0 $** en excluant les équipements coûteux facturés en continu (comme Azure Firewall ou VPN Gateway) et en détruisant les ressources après chaque session de lab.

## Architecture

![Architecture](./diagrams/architecture.png)

## Technologies utilisées

| Catégorie | Technologie | Rôle dans le projet |
| :--- | :--- | :--- |
| **Fournisseur Cloud** | Microsoft Azure | Réseau Hub-and-Spoke, gouvernance, compute, stockage et monitoring |
| **Infrastructure as Code** | Terraform | Provisionnement modulaire avec Remote State et verrouillage par blob lease |
| **Automatisation CI/CD** | GitHub Actions | Validation, scan de sécurité, `plan`, approbation manuelle, `apply` et détection de drift |
| **Authentification** | OpenID Connect (OIDC) & Microsoft Entra ID | Authentification fédérée sans mot de passe ni secret statique entre GitHub Actions et Azure |
| **Conteneurs** | Docker & Azure Container Apps | Application web conteneurisée avec scale-to-zero (`min_replicas = 0`) |
| **Sécurité & Secrets** | Azure Key Vault, RBAC, Azure Policy & Managed Identities | Accès au moindre privilège, gestion des secrets, conformité et Private Endpoints |
| **Observabilité** | Azure Monitor, Log Analytics & Application Insights | Logs centralisés, métriques, traces distribuées et alertes automatisées |
| **Qualité & Scan de sécurité** | `tflint`, `tfsec` & `trivy` | Analyse statique et scan de vulnérabilités IaC/conteneurs dans les Pull Requests |

## Structure du dépôt

```text
azure-enterprise-cloud-platform/
├── .github/workflows/   # Pipelines CI/CD (PR plan/scan, déploiement, drift detection)
├── app/                 # Application web conteneurisée & Dockerfile
├── bootstrap/           # Storage Account du Remote State & configuration OIDC
├── diagrams/            # Diagramme d'architecture & captures de validation
├── docs/
│   ├── adr/             # Architecture Decision Records (décisions d'architecture)
│   └── runbooks/        # Procédures de dépannage d'incidents & nettoyage
├── environments/dev/    # Configuration de l'environnement dev
├── modules/             # Modules Terraform réutilisables (networking, security, compute, monitoring)
├── README.md            # Documentation en anglais
└── README.fr.md         # Documentation en français
