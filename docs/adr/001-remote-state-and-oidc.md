
# ADR 001 — Remote State Backend & GitHub Actions OIDC Authentication


## English

### Context
This platform runs on a personal Azure Pay-As-You-Go subscription while following enterprise security and CI/CD standards. Two foundational needs had to be solved before building infrastructure modules:
1. Storing Terraform state safely with locking and recovery outside the local workstation.
2. Authenticating GitHub Actions to Azure without storing long-lived static secrets.

### Decision
1. **Isolated Remote State (`bootstrap/`):**
   Provision a dedicated Resource Group (`rg-azent-tfstate`), a hardened Storage Account (`Standard LRS`, TLS 1.2 enforced, HTTPS only, public access disabled, versioning and 7-day soft-delete enabled), and a private `tfstate` container. Azure Blob Storage automatically provides state locking via blob leases.
2. **Passwordless CI/CD via OIDC:**
   Use a Microsoft Entra ID App Registration (`sp-azent-github-oidc`) with **0 client secrets** and **3 federated credentials** scoped strictly to:
   - Pull Requests (`pull_request`)
   - Default branch (`refs/heads/main`)
   - Protected environment (`environment:dev`)

   Least-privilege RBAC roles assigned:
   - `Contributor` at the subscription scope (resource provisioning)
   - `Storage Blob Data Contributor` scoped solely to the `tfstate` Storage Account

### Cost Impact
- Remote State (`Standard LRS` Storage Account): a few cents per month.
- Azure Cost Management budget (`$20/month`), Microsoft Entra ID App Registration, and OIDC federation: **$0/month**.

### Consequences
- State is protected against accidental deletion, corruption, and concurrent runs.
- Zero static credentials to leak or rotate in GitHub.
- `bootstrap/` must remain deployed while workload environments are active.

---

## Français

### Contexte
Cette plateforme tourne sur un abonnement personnel Azure Pay-As-You-Go tout en appliquant des standards d'entreprise. Deux besoins fondateurs devaient être résolus avant d'écrire les modules d'infrastructure :
1. Stocker l'état Terraform de façon sécurisée avec verrouillage et reprise, hors du poste local.
2. Authentifier GitHub Actions auprès d'Azure sans stocker de secrets statiques à longue durée de vie.

### Décision
1. **Remote State isolé (`bootstrap/`) :**
   Déployer un Resource Group dédié (`rg-azent-tfstate`), un Storage Account durci (`Standard LRS`, TLS 1.2 forcé, HTTPS uniquement, accès public bloqué, versioning et soft-delete 7 jours) et un conteneur privé `tfstate`. Azure Blob Storage gère automatiquement le verrouillage via *blob lease*.
2. **CI/CD sans secret via OIDC :**
   Utiliser une App Registration Microsoft Entra ID (`sp-azent-github-oidc`) avec **0 secret client** et **3 federated credentials** restreints strictement à :
   - Pull Requests (`pull_request`)
   - Branche principale (`refs/heads/main`)
   - Environnement protégé (`environment:dev`)

   Rôles RBAC au moindre privilège attribués :
   - `Contributor` sur l'abonnement (provisionnement des ressources)
   - `Storage Blob Data Contributor` uniquement sur le Storage Account du `tfstate`

### Impact coût
- Remote State (Storage Account `Standard LRS`) : quelques centimes par mois.
- Budget Azure Cost Management (`20 $/mois`), App Registration Entra ID et fédération OIDC : **0 $/mois**.

### Conséquences
- L'état Terraform est protégé contre la suppression, la corruption et les exécutions concurrentes.
- Aucun secret statique à faire fuiter ni à renouveler dans GitHub.
- Le dossier `bootstrap/` doit rester déployé tant que les environnements de travail sont actifs.