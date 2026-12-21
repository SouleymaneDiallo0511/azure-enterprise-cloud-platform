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
├── bootstrap/           # Storage Account du Remote State & budget mensuel
├── diagrams/            # Diagramme d'architecture & captures de validation
├── docs/
│   ├── adr/             # Architecture Decision Records (décisions d'architecture)
│   └── runbooks/        # Procédures de dépannage d'incidents & nettoyage
├── environments/dev/    # Configuration de l'environnement dev
├── modules/             # Modules Terraform réutilisables (networking, security, compute, monitoring)
├── README.md            # Documentation en anglais
└── README.fr.md         # Documentation en français
```

## Avancement Semaine 1 — Fondations & Identité

* **Backend Remote State (`bootstrap/`) :** Déploiement du Resource Group dédié (`rg-azent-tfstate`), du Storage Account durci (`Standard LRS`, TLS 1.2, HTTPS uniquement, accès public bloqué, versioning & soft-delete 7 jours) et du conteneur privé `tfstate` avec verrouillage par blob lease.
* **Garde-fou des coûts :** Budget mensuel Azure Cost Management au niveau de l'abonnement (`20 $`, alertes à 50 % / 80 % du réel et 100 % du prévisionnel).
* **Authentification sans secret (OIDC) :** App Registration Microsoft Entra ID (`sp-azent-github-oidc`) avec **0 secret client** et **3 federated credentials** (`github-pr`, `github-main`, `github-env-dev`). `AZURE_CLIENT_ID`, `AZURE_TENANT_ID` et `AZURE_SUBSCRIPTION_ID` ajoutés dans les secrets GitHub.
* **Décision d'architecture :** Documentée dans [ADR 001 — Remote State & OIDC](./docs/adr/001-remote-state-and-oidc.md).

### Captures de vérification

* **Storage Account du Remote State (conteneur privé, TLS 1.2, versioning & soft-delete) :**

![Storage Account du Remote State](./diagrams/storage_account.png)

* **Microsoft Entra ID — Informations d'identification fédérées OIDC (0 secret statique) :**

![Informations d'identification fédérées OIDC](./diagrams/oidc-federated-credentials.png)

## Détails de l'architecture

> _À compléter en Semaine 2 (VNets Hub-and-Spoke, sous-réseaux, NSGs, VNet Peering, Private Endpoints et Private DNS Zones)._

## Optimisation des coûts

> _À compléter sur les Semaines 1 à 3 (alertes budget Pay-As-You-Go, ressources coûteuses exclues, Container Apps scale-to-zero et Bastion éphémère)._

## Pipeline CI/CD

> _À compléter en Semaine 4 (vérifications Pull Request, scan de sécurité, approbation manuelle, déploiement OIDC et détection de drift planifiée)._

## Déploiement et destruction

### 1. Prérequis
* Azure CLI (`az`) connecté au bon tenant
* Terraform `>= 1.6.0`
* Accès à **Settings → Secrets and variables → Actions** du dépôt GitHub

### 2. Bootstrap du Remote State & budget (à exécuter une seule fois)
Cette étape crée le Resource Group isolé, le Storage Account durci (TLS 1.2, HTTPS uniquement, versioning, soft-delete 7 jours), le conteneur privé `tfstate` et le budget mensuel Azure Cost Management.

```bash
az login --tenant <TENANT_ID>
az account set --subscription <SUBSCRIPTION_ID>

cd bootstrap
cp terraform.tfvars.example terraform.tfvars   # Renseigner alert_email et budget_start_date
terraform init
terraform fmt -check && terraform validate
terraform plan
terraform apply
terraform output                               # Conserver les outputs pour le backend et OIDC
```

### 3. Configuration OIDC pour GitHub Actions (sans secret statique)
Au lieu d'un client secret statique, créer une App Registration Microsoft Entra ID avec des *federated credentials* pour `pull_request`, `main` et l'environnement `dev` :

```bash
# Créer l'App Registration et le Service Principal
APP_ID=$(az ad app create --display-name sp-azent-github-oidc --query appId -o tsv)
az ad sp create --id $APP_ID

# Attribuer les rôles RBAC au moindre privilège
az role assignment create --assignee $APP_ID --role "Contributor" --scope "/subscriptions/<SUBSCRIPTION_ID>"
az role assignment create --assignee $APP_ID --role "Storage Blob Data Contributor" \
  --scope "/subscriptions/<SUBSCRIPTION_ID>/resourceGroups/<TFSTATE_RG>/providers/Microsoft.Storage/storageAccounts/<TFSTATE_STORAGE_ACCOUNT>"
```

Ajouter ensuite `AZURE_CLIENT_ID`, `AZURE_TENANT_ID` et `AZURE_SUBSCRIPTION_ID` dans **Settings → Secrets and variables → Actions**.

### 4. Nettoyage
> _Les commandes `terraform destroy` des workloads seront ajoutées dès la Semaine 2. Conserver `bootstrap/` actif tant que les environnements sont utilisés._

## Critères d'acceptation (1/13)

- [ ] Architecture documentée et justifiée
- [ ] Code Terraform modulaire et réutilisable
- [x] Remote State correctement configuré avec verrouillage
- [ ] Réseaux Hub-and-Spoke testés
- [ ] Private Endpoints et DNS privé validés
- [ ] RBAC et Managed Identities testés
- [ ] Application conteneurisée fonctionnelle sur Azure Container Apps
- [ ] Pipeline CI/CD opérationnel avec authentification OIDC
- [ ] Scan de sécurité intégré (`tflint`, `tfsec`, `trivy`)
- [ ] Monitoring et règles d'alerte testés
- [ ] Scénarios d'incidents documentés dans les runbooks
- [ ] Coûts contrôlés et nettoyage vérifié
- [ ] README bilingue (EN/FR), diagrammes et démonstration terminés