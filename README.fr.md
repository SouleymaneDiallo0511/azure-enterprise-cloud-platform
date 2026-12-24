**[English](./README.md) | [Français](./README.fr.md)**

# Enterprise Azure Cloud Platform — Terraform & GitHub Actions

Une Landing Zone Azure d'inspiration entreprise et à faible coût avec pipeline GitOps CI/CD, construite avec Terraform et GitHub Actions. Ce dépôt démontre une architecture cloud de niveau production, sécurisée, automatisée et gouvernée en termes de coûts sur un abonnement personnel Azure Pay-As-You-Go.

## Objectif du projet
- **Problème résolu** : Beaucoup de portfolios cloud se limitent à des machines virtuelles déployées manuellement. En entreprise, on attend de l'Infrastructure as Code (IaC) modulaire, du réseau Zero Trust, une authentification CI/CD sans secrets statiques, du scan de sécurité automatisé, de l'observabilité et une maîtrise stricte des coûts.
- **Approche** : Construire une plateforme Hub-and-Spoke de niveau entreprise avec Azure Container Apps (scale-to-zero), des Private Endpoints, des Managed Identities et OIDC, tout en maintenant les coûts au minimum en excluant les équipements coûteux facturés en continu (comme Azure Firewall ou VPN Gateway) et en détruisant les ressources de lab après chaque session.

## Architecture
- **Réseau Hub-and-Spoke (`rg-azent-network-dev`)** : `vnet-azent-hub-dev`, `vnet-azent-spoke-dev`, peering bidirectionnel, segmentation en sous-réseaux et `nsg-azent-spoke-aca-dev`.
- **Sécurité et gouvernance Zero Trust (`rg-azent-security-dev`)** : identité managée assignée par l'utilisateur (`id-azent-workload-dev`), Key Vault (`kv-azent-dev-z0noo`) avec RBAC, accès réseau public désactivé et protection contre la purge, plus Azure Policies au niveau abonnement (régions autorisées et tags obligatoires).
- **Connectivité privée et DNS (`rg-azent-pe-dev`)** : Private Endpoints (`pe-azent-dev-kv`, `pe-azent-dev-blob`) et zones DNS privées (`privatelink.vaultcore.azure.net`, `privatelink.blob.core.windows.net`) liées aux VNets Hub et Spoke.

![Architecture](./diagrams/architecture.png)

## Technologies utilisées
| Catégorie | Technologie | Rôle dans le projet |
| :--- | :--- | :--- |
| Fournisseur Cloud | Microsoft Azure | Réseau Hub-and-Spoke, gouvernance, compute, stockage et monitoring |
| Infrastructure as Code | Terraform | Provisionnement modulaire avec Remote State et verrouillage par blob lease |
| Automatisation CI/CD | GitHub Actions | Validation, scan de sécurité, plan, approbation manuelle, apply et détection de drift |
| Authentification | OpenID Connect (OIDC) & Microsoft Entra ID | Authentification fédérée sans mot de passe ni secret statique entre GitHub Actions et Azure |
| Conteneurs | Docker & Azure Container Apps | Application web conteneurisée avec scale-to-zero (`min_replicas = 0`) |
| Sécurité & Secrets | Azure Key Vault, RBAC, Azure Policy & Managed Identities | Accès au moindre privilège, gestion des secrets, conformité et Private Endpoints |
| Observabilité | Azure Monitor, Log Analytics & Application Insights | Logs centralisés, métriques, traces distribuées et alertes automatisées |
| Qualité & Scan de sécurité | `tflint`, `tfsec` & `trivy` | Analyse statique et scan de vulnérabilités IaC/conteneurs dans les Pull Requests |

## Structure du dépôt
~~~text
azure-enterprise-cloud-platform/
├── .github/workflows/   # Pipelines CI/CD (PR plan/scan, déploiement, drift detection)
├── app/                 # Application web conteneurisée & Dockerfile
├── bootstrap/           # Storage Account du Remote State, budget & script d'automatisation OIDC
├── diagrams/            # Diagramme d'architecture & captures de validation
├── docs/
│   ├── adr/             # Architecture Decision Records (décisions d'architecture)
│   └── runbooks/        # Procédures de dépannage d'incidents & nettoyage
├── environments/dev/    # Configuration de l'environnement dev
├── modules/             # Modules Terraform réutilisables (networking, security, private-endpoints, compute, monitoring)
├── README.md            # Documentation en anglais
└── README.fr.md         # Documentation en français
~~~

## Fondations & Identité
- **Backend Remote State (`bootstrap/`)** : Resource Group dédié (`rg-azent-tfstate`), Storage Account durci (`stazenttfstatet372q9`, Standard LRS, TLS 1.2, HTTPS uniquement, accès public bloqué, versioning & soft-delete 7 jours) et conteneur privé `tfstate` avec verrouillage par blob lease.
- **Garde-fou des coûts** : Budget mensuel Azure Cost Management au niveau de l'abonnement (20 $, alertes à 50 % / 80 % du réel et 100 % du prévisionnel).
- **Authentification sans secret (OIDC)** : App Registration Microsoft Entra ID (`sp-azent-github-oidc`) avec 0 secret client et 3 federated credentials (`github-pr`, `github-main`, `github-env-dev`), associée aux secrets GitHub `AZURE_CLIENT_ID`, `AZURE_TENANT_ID` et `AZURE_SUBSCRIPTION_ID`.
- **Décision d'architecture** : Documentée dans [ADR 001 — Remote State & OIDC](./docs/adr/001-remote-state-and-oidc.md).

## Captures de vérification
- **Storage Account du Remote State (conteneur privé, TLS 1.2, versioning & soft-delete)** :
  ![Storage Account Remote State](./diagrams/storage_account.png)
- **Microsoft Entra ID — Informations d'identification fédérées OIDC (0 secret statique)** :
  ![OIDC Federated Credentials](./diagrams/oidc-federated-credentials.png)
- **Réseau Hub-and-Spoke (`rg-azent-network-dev`)** :
  ![Groupe de ressources réseau](./diagrams/rg-network-dev.png)
- **Private Endpoints et zones DNS privées (`rg-azent-pe-dev`)** :
  ![Groupe de ressources Private Endpoints](./diagrams/rg-pe-dev.png)
- **Sécurité Zero Trust et identité (`rg-azent-security-dev`)** :
  ![Groupe de ressources sécurité](./diagrams/rg-security-dev.png)

## Déploiement et destruction
### 1. Prérequis
- Azure CLI (`az`) connecté au bon tenant
- Terraform `>= 1.6.0`
- PowerShell (`pwsh`) si tu utilises le script d'automatisation OIDC
- Accès à Settings → Secrets and variables → Actions du dépôt GitHub

### 2. Bootstrap du Remote State & budget (à exécuter une seule fois)
Crée le Resource Group isolé, le Storage Account durci (TLS 1.2, HTTPS uniquement, versioning, soft-delete 7 jours), le conteneur privé `tfstate` et le budget mensuel Azure Cost Management.
~~~powershell
az login --tenant <TENANT_ID>
az account set --subscription <SUBSCRIPTION_ID>
cd bootstrap
cp terraform.tfvars.example terraform.tfvars   # Renseigner alert_email et budget_start_date
terraform init
terraform fmt -check && terraform validate
terraform plan
terraform apply
terraform output                               # Conserver les outputs pour le backend et OIDC setup
~~~

### 3. Configuration OIDC pour GitHub Actions (sans secret statique)
Tu peux mettre en place l'App Registration Entra ID, les rôles RBAC (`Contributor` sur l'abonnement et `Storage Blob Data Contributor` sur le Storage Account `tfstate`) et les 3 federated credentials (`github-pr`, `github-main`, `github-env-dev`) par script (recommandé pour la reproductibilité) ou manuellement dans le portail.

#### Option A — Script automatisé (recommandé)
~~~powershell
az login --tenant <TENANT_ID>

./bootstrap/setup-oidc.ps1 `
  -SubscriptionId "<SUBSCRIPTION_ID>" `
  -TenantId "<TENANT_ID>" `
  -GitHubRepo "<GITHUB_OWNER>/<REPO_NAME>" `
  -TfstateResourceGroup "<TFSTATE_RESOURCE_GROUP_NAME>" `
  -TfstateStorageAccount "<TFSTATE_STORAGE_ACCOUNT_NAME>"
~~~

#### Option B — Configuration manuelle dans le portail
1. Dans Microsoft Entra ID → Inscriptions d'applications, créer `sp-azent-github-oidc` et copier l'ID d'application (client).
2. Attribuer `Contributor` sur l'abonnement et `Storage Blob Data Contributor` sur le Storage Account `tfstate` via Contrôle d'accès (IAM).
3. Dans Certificats & secrets → Informations d'identification fédérées, ajouter 3 justificatifs GitHub Actions avec 0 secret client : `github-pr` (`pull_request`), `github-main` (`ref:refs/heads/main`) et `github-env-dev` (`environment:dev`).

Dans les deux cas, ajoute `AZURE_CLIENT_ID`, `AZURE_TENANT_ID` et `AZURE_SUBSCRIPTION_ID` dans Settings → Secrets and variables → Actions.

### 4. Nettoyage
Conserve `bootstrap/` actif tant que le Remote State est utilisé. Détruis les ressources d'environnement/workload via leurs configurations Terraform dédiées après chaque session de lab.

## Critères d'acceptation (6/13)
- [x] Architecture documentée et justifiée
- [x] Code Terraform modulaire et réutilisable
- [x] Remote State correctement configuré avec verrouillage
- [x] Réseaux Hub-and-Spoke testés
- [x] Private Endpoints et DNS privé validés
- [x] RBAC et Managed Identities testés
- [ ] Application conteneurisée fonctionnelle sur Azure Container Apps
- [ ] Pipeline CI/CD opérationnel avec authentification OIDC
- [ ] Scan de sécurité intégré (`tflint`, `tfsec`, `trivy`)
- [ ] Monitoring et règles d'alerte testés
- [ ] Scénarios d'incidents documentés dans les runbooks
- [ ] Coûts contrôlés et nettoyage vérifié
- [ ] README bilingue (EN/FR), diagrammes et démonstration terminés