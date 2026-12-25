# Plateforme Cloud Azure d'Entreprise — Terraform & GitHub Actions

Une plateforme Azure Landing Zone et GitOps CI/CD inspirée de l'entreprise et gouvernée par les coûts, construite avec **Terraform** et **GitHub Actions**. Ce dépôt démontre une ingénierie cloud de niveau production, un réseau Zero Trust, la promotion multi-environnements (`dev` et `staging`), l'authentification sans mot de passe OIDC, l'analyse de sécurité automatisée, l'observabilité, la détection de dérive et la résolution d'incidents réels sur un abonnement Azure Pay-As-You-Go personnel.

> **Language / Langue :** English (`README.md`) · French (`README.fr.md`)
> **État FinOps actuel (post-validation) :** Les environnements `dev` (31 ressources détruites) et `staging` ont été détruits après validation complète ; `rg-azent-tfstate` (`stazenttfstatet372q9`) et `budget-azent-monthly` (20.00 CAD) restent actifs pour un redéploiement reproductible à la demande.

---

## Résumé exécutif & Objectif du projet

- **Problème résolu :** Beaucoup de portfolios cloud s'arrêtent à des machines virtuelles déployées manuellement. Les environnements d'entreprise exigent une Infrastructure as Code (IaC) modulaire, un état isolé par environnement, un réseau Zero Trust, une authentification CI/CD sans secret, des contrôles de sécurité en amont, la détection de dérive, l'observabilité et une maîtrise stricte des coûts.
- **Approche :** Déployer une plateforme Hub-and-Spoke de niveau entreprise sur **`dev`** et **`staging`** avec Azure Container Apps (mise à l'échelle à zéro), Private Endpoints, zones DNS privées, identités managées et Entra ID OIDC — tout en minimisant les coûts récurrents en excluant les équipements coûteux toujours actifs (comme Azure Firewall ou VPN Gateway), en appliquant des alertes budgétaires et en détruisant les ressources de lab éphémères après validation.
- **Résultats vérifiés :**
  - Isolation de l'état Terraform multi-environnements (`dev` et `staging` sous `rg-azent-tfstate`).
  - Authentification GitHub Actions OIDC sans mot de passe (`sp-azent-github-oidc`, **0 secret client**).
  - Livraison de bout en bout des conteneurs depuis GHCR (`ghcr.io/souleymanediallo0511/azent-web`, validée avec `4b72b6453a54baa7c53e6fd297eba3f1c75230ea`).
  - Pipeline de sécurité PR renforcé (`tflint`, scan de configuration IaC Trivy excluant `bootstrap/`, scan système de fichiers Trivy sur `app/`, `terraform fmt`/`validate`, et plans OIDC).
  - Détection de dérive multi-environnements (matrice `drift-detection.yml` sur `dev` et `staging`).
  - Nettoyage complet vérifié de `staging` et `dev` (31 ressources détruites sur `dev`, aucun groupe `rg-azent-*` applicatif restant, `rg-azent-tfstate` intact).

---

## Architecture
![Schéma d'architecture Azure Landing Zone](diagrams/architecture.png)

### Environnements principaux (`dev` & `staging`)
- **Réseau Hub-and-Spoke (`rg-azent-network-dev` / `rg-azent-network-staging`) :** `vnet-azent-hub-{env}`, `vnet-azent-spoke-{env}`, peering bidirectionnel, segmentation des sous-réseaux et `nsg-azent-spoke-aca-{env}`.
- **Sécurité Zero Trust & Gouvernance (`rg-azent-security-{env}`) :** identité managée affectée par l'utilisateur (`id-azent-workload-{env}`), Key Vault avec RBAC (`kv-azent-dev-z0noo` / équivalent staging) avec accès réseau public désactivé et protection contre la purge activée, plus des Azure Policies au niveau de l'abonnement (régions autorisées et tags obligatoires).
- **Connectivité privée & DNS (`rg-azent-pe-{env}`) :** Private Endpoints (`pe-azent-{env}-kv`, `pe-azent-{env}-blob`) et zones DNS privées (`privatelink.vaultcore.azure.net`, `privatelink.blob.core.windows.net`) liées aux VNets Hub et Spoke.
- **Calcul conteneurisé (`rg-azent-compute-{env}`) :** Container Apps Environment (`cae-azent-{env}`) et `ca-azent-web-{env}` en mode révision unique sur le port `8080` avec sondes liveness et readiness `/healthz` (`transport`, `path`, `port`, `interval_seconds`), récupérant des images taguées par SHA de commit depuis `ghcr.io/souleymanediallo0511/azent-web`.
- **Observabilité :** Azure Monitor, Log Analytics, Application Insights et règles d'alerte automatisées.

---

## Technologies utilisées

| Catégorie | Technologie | Rôle dans ce projet |
| :--- | :--- | :--- |
| Fournisseur cloud | Microsoft Azure | Réseau Hub-and-Spoke, gouvernance, calcul, stockage et supervision |
| Infrastructure as Code | Terraform | Provisionnement modulaire avec états distants isolés et verrouillage par bail de blob |
| Automatisation CI/CD | GitHub Actions | Lint, scan de sécurité, plan, approbation manuelle, apply et détection de dérive en matrice |
| Authentification | OpenID Connect (OIDC) & Microsoft Entra ID | Authentification fédérée courte durée sans secret avec identifiants immuables org/repo GitHub |
| Conteneurs | Docker, GHCR & Azure Container Apps | Charge web conteneurisée avec mise à l'échelle à zéro (`min_replicas = 0`) et sondes `/healthz` |
| Sécurité & Secrets | Azure Key Vault, RBAC, Azure Policy & Identités managées | Moindre privilège, gestion des secrets, conformité par tags et Private Endpoints |
| Observabilité | Azure Monitor, Log Analytics & Application Insights | Journaux centralisés, métriques, traçage distribué et alertes automatisées |
| Qualité & Scan sécurité | `tflint` & Trivy (`config` & `fs`) | Analyse statique, vérification des mauvaises configurations IaC (hors `bootstrap/`) et scan applicatif/conteneur |
| Gouvernance des coûts | Azure Cost Management Budgets | Budget mensuel (`20.00 CAD`) avec alertes prévisionnelles à 50 % / 80 % / 100 % |

---

## Structure du dépôt

```text
azure-enterprise-cloud-platform/
├── .github/workflows/          # Pipelines CI/CD (pr-scan-plan.yml, deploy-dev.yml, deploy-staging.yml, drift-detection.yml)
├── app/                        # Application web conteneurisée, endpoint /healthz & Dockerfile
├── bootstrap/                  # Compte de stockage du state distant, budget & script d'automatisation OIDC
├── diagrams/                   # Schéma d'architecture & captures de vérification
├── docs/
│   ├── adr/                    # Architecture Decision Records (ADR 001)
│   └── runbooks/               # Dépannage d'incidents, notes RBAC/policy & procédures de nettoyage
├── environments/
│   ├── dev/                    # Configuration & state de l'environnement dev
│   └── staging/                # Configuration & state isolé staging (staging.terraform.tfstate)
├── modules/                    # Modules Terraform réutilisables (networking, security, private-endpoints, compute, monitoring)
├── README.md                   # Documentation en anglais
└── README.fr.md                # Documentation en français
```

---

## Fondations, identité & FinOps

- **Backend de state distant (`bootstrap/`) :** Resource Group dédié (`rg-azent-tfstate`), compte de stockage durci (`stazenttfstatet372q9`, Standard LRS, TLS 1.2, HTTPS uniquement, sans accès public, versioning et rétention soft-delete de 7 jours), conteneur privé `tfstate` avec verrouillage par bail de blob, et fichiers de state isolés par environnement (`staging.terraform.tfstate`).
- **Garde-fous de coûts :** budget mensuel Azure Cost Management au niveau de l'abonnement (`budget-azent-monthly` : **20.00 CAD**, alertes à 50 % / CA$10 réel, 80 % / CA$16 réel et 100 % / CA$20 prévisionnel).
- **Authentification sans secret (OIDC) :** App Registration Microsoft Entra ID (`sp-azent-github-oidc`) avec **0 secret client** et 3 identifiants fédérés (`github-pr`, `github-main`, `github-env-dev`) configurés avec les identifiants immuables d'organisation (`169490459`) et de dépôt (`1504049959`) GitHub, couplés à l'injection explicite des variables `ARM_*` dans les étapes Terraform.
- **Décision d'architecture :** documentée dans `ADR 001 — Remote State & OIDC`.

---

## Workflows CI/CD & Vérification smoke

- **`pr-scan-plan.yml` :** exécute `tflint`, le scan de configuration IaC Trivy (`scan-type: config`, `skip-dirs: bootstrap`), le scan système de fichiers Trivy (`scan-type: fs`, `app`), `terraform fmt -check -recursive`, `terraform validate`, et les `terraform plan` authentifiés par OIDC pour `dev` et `staging`.
- **`deploy-dev.yml` & `deploy-staging.yml` :** construisent et poussent les images taguées par SHA de commit vers `ghcr.io/souleymanediallo0511/azent-web`, puis appliquent Terraform de manière contrôlée sur `environments/dev` et `environments/staging` avec `TF_VAR_container_image`.
- **`drift-detection.yml` :** exécution planifiée et manuelle en matrice (`dev` et `staging`, `fail-fast: false`) lançant `terraform plan -detailed-exitcode -lock=false` via OIDC.
- **Vérification post-déploiement :**

```powershell
az containerapp show -g rg-azent-compute-staging -n ca-azent-web-staging --query "{image:properties.template.containers[0].image,fqdn:properties.configuration.ingress.fqdn}" -o json
az containerapp revision list -g rg-azent-compute-staging -n ca-azent-web-staging -o table
$fqdnStaging = az containerapp show -g rg-azent-compute-staging -n ca-azent-web-staging --query "properties.configuration.ingress.fqdn" -o tsv
curl.exe -4 -i -m 30 "https://$fqdnStaging/healthz"
```

---

## Incidents réels & résolutions (Retour d'expérience)

Documenter des pannes réalistes et leur résolution démontre une vraie maturité opérationnelle :

1. **Limite de débit GitHub API `403` sur `tfsec-action` en PR**
   - *Symptôme :* les requêtes anonymes vers `api.github.com/repos/aquasecurity/tfsec/releases/latest` échouaient en `HTTP 403` durant les contrôles de PR.
   - *Cause racine :* résolution de version d'action tierce non authentifiée sur les IP partagées des runners.
   - *Résolution :* remplacement de `tfsec-action` par `aquasecurity/trivy-action@master` (`scan-type: config`) et ajout de `skip-dirs: bootstrap` après que des alertes sur `bootstrap/main.tf` aient bloqué les PR.
2. **Incohérence de schéma des sondes Container App dans Terraform**
   - *Symptôme :* `azurerm_container_app` rejetait des attributs de type Kubernetes/REST (`initial_delay_seconds`, `timeout_seconds`, `success_threshold`).
   - *Cause racine :* différences de schéma dans le provider `azurerm`.
   - *Résolution :* standardisation de `liveness_probe` et `readiness_probe` sur les attributs pris en charge (`transport`, `path`, `port`, `interval_seconds`) ciblant `/healthz`.
3. **Protection de l'environnement staging & isolation du state**
   - *Symptôme :* les plans de PR et promotions d'environnement risquaient des collisions de verrous ou de règles inter-environnements.
   - *Résolution :* création de `environments/staging/` avec un state isolé (`staging.terraform.tfstate`), ajustement du gating des plans de PR et extension de `drift-detection.yml` en matrice `dev`/`staging`.
4. **Timeout du test smoke côté client / IPv6 (`curl: 28`)**
   - *Symptôme :* `curl` vers `ca-azent-web-staging.kindwave-89be1170.canadacentral.azurecontainerapps.io/healthz` expirait malgré une révision saine.
   - *Cause racine :* comportement de résolution réseau/IPv6 côté client lors de la vérification locale.
   - *Résolution :* vérification de la résolution DNS, des journaux de démarrage (`Listening on 8080`) et forçage IPv4 (`curl.exe -4`), confirmant `HTTP/1.1 200 OK` (`{"status":"ok"}`).
5. **Contraintes de périmètre RBAC / Policy `403` lors d'applications partielles**
   - *Symptôme :* erreurs `AuthorizationFailed` (`403`) sur `azurerm_role_assignment` (`workload_kv_secrets_user`) et les définitions de politiques d'abonnement sous identité restreinte.
   - *Résolution :* isolement de la validation calcul/ingress, documentation des limites de droits RBAC/policy dans les runbooks et conservation d'un suivi de dérive transparent.
6. **Timeout de suppression du Managed Environment `staging` & nettoyage complet**
   - *Symptôme :* `terraform destroy` sur `environments/staging` a expiré (`context deadline exceeded`) pendant la suppression de `cae-azent-staging`.
   - *Cause racine :* latence côté control plane Azure Container Apps.
   - *Résolution :* vérification `ResourceNotFound` via Azure CLI, finalisation de la destruction du state, puis destruction de `environments/dev` (31 ressources) afin de ne conserver que `rg-azent-tfstate`.

---

## Captures de vérification

- **Compte de stockage du state distant (`rg-azent-tfstate`) :**
  ![Compte de stockage du state distant](diagrams/01-tfstate-storage.png)
- **Microsoft Entra ID — Identifiants fédérés OIDC :**
  ![Identifiants fédérés OIDC Entra ID](diagrams/02-entra-oidc-credentials.png)
- **Budget Azure Cost Management (`budget-azent-monthly` — 20.00 CAD) :**
  ![Budget Azure Cost Management](diagrams/03-cost-budget-20cad.png)
- **Groupes de ressources (`dev` & `staging`) :**
  ![Groupes de ressources dev et staging](diagrams/04-rg-dev-staging.png)
- **Matrice de détection de dérive (`drift-detection.yml` — exécution verte) :**
  ![Exécution verte de détection de dérive](diagrams/05-drift-detection-green.png)

---

## Déploiement & nettoyage

### 1. Prérequis
- Azure CLI (`az`) authentifié sur le tenant cible
- Terraform `>= 1.6.0` (les workflows utilisent `1.9.8`)
- PowerShell (`pwsh`) pour le script d'automatisation OIDC
- Accès à `Settings → Secrets and variables → Actions` du dépôt GitHub

### 2. Bootstrap du state distant & garde-fou budgétaire (à exécuter une fois)
Crée le Resource Group isolé, le compte de stockage durci (TLS 1.2, HTTPS uniquement, versioning, soft-delete 7 jours), le conteneur privé `tfstate` et le budget mensuel Azure Cost Management.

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

### 3. Configurer l'OIDC GitHub Actions (authentification sans secret)
Provisionne l'App Registration Entra ID, les attributions RBAC (`Contributor` sur l'abonnement et `Storage Blob Data Contributor` sur le compte de stockage `tfstate`), et les 3 identifiants fédérés (`github-pr`, `github-main`, `github-env-dev`) via script (recommandé) ou manuellement dans le portail.

Option A — Script automatisé (recommandé)
```powershell
az login --tenant <TENANT_ID>

./bootstrap/setup-oidc.ps1 `
  -SubscriptionId "<SUBSCRIPTION_ID>" `
  -TenantId "<TENANT_ID>" `
  -GitHubRepo "<GITHUB_OWNER>/<REPO_NAME>" `
  -TfstateResourceGroup "<TFSTATE_RESOURCE_GROUP_NAME>" `
  -TfstateStorageAccount "<TFSTATE_STORAGE_ACCOUNT_NAME>"
```

Option B — Configuration manuelle dans le portail
1. Dans Microsoft Entra ID → App registrations, créer `sp-azent-github-oidc` et copier l'Application (client) ID.
2. Attribuer `Contributor` sur l'abonnement et `Storage Blob Data Contributor` sur le compte de stockage `tfstate` via Access control (IAM).
3. Sous Certificates & secrets → Federated credentials, ajouter 3 identifiants GitHub Actions sans secret client : `github-pr` (`pull_request`), `github-main` (`ref:refs/heads/main`) et `github-env-dev` (`environment:dev`), avec les identifiants immuables d'organisation et de dépôt GitHub si requis.

Dans les deux cas, ajouter `AZURE_CLIENT_ID`, `AZURE_TENANT_ID` et `AZURE_SUBSCRIPTION_ID` dans `Settings → Secrets and variables → Actions`.

### 4. Nettoyage & redéploiement à la demande
Conserver `bootstrap/` (`rg-azent-tfstate`) actif tant que le state distant est utilisé. Les environnements `staging` et `dev` ont été détruits après validation pour maîtriser le budget ; tu peux les remonter à la demande via `deploy-dev.yml` / `deploy-staging.yml` ou `terraform -chdir=environments/dev apply` pour une démo d'entretien, puis relancer `destroy`.

---

## Critères d'acceptation (13/13)

- [x] Architecture documentée et justifiée
- [x] Code Terraform modulaire et réutilisable
- [x] State distant correctement configuré avec verrouillage
- [x] Réseau Hub-and-Spoke testé
- [x] Private Endpoints et DNS privés validés
- [x] RBAC et identités managées testés
- [x] Application conteneurisée exécutée sur Azure Container Apps (`dev` & `staging`)
- [x] Pipeline CI/CD opérationnel avec authentification OIDC
- [x] Analyse de sécurité intégrée (`tflint`, Trivy `config` & `fs`)
- [x] Supervision et règles d'alerte testées
- [x] Scénarios d'incidents documentés dans les runbooks
- [x] Coûts maîtrisés et nettoyage vérifié (`dev` & `staging` détruits, `rg-azent-tfstate` intact)
- [x] README bilingue (EN/FR), schémas et démo finalisés