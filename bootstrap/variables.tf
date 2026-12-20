# ==============================================================================
# FILE / FICHIER : bootstrap/variables.tf
# EN: Defines input variables for naming, location, tagging, and cost guardrails.
# FR: Définit les variables d'entrée pour le nommage, la région, les tags et
#     la protection des coûts.
# ==============================================================================

variable "project_name" {
  description = "EN: Short project prefix used for resource naming. / FR: Préfixe court du projet utilisé pour le nommage."
  type        = string
  default     = "azent"
}

variable "location" {
  description = "EN: Primary Azure region for bootstrap resources. / FR: Région Azure principale pour le bootstrap."
  type        = string
  default     = "canadacentral"
}

variable "budget_amount" {
  description = "EN: Monthly Azure budget threshold (in your subscription currency). / FR: Seuil mensuel du budget Azure (dans la devise de l'abonnement)."
  type        = number
  default     = 20
}

variable "budget_start_date" {
  description = "EN: First day of the month for the budget start (YYYY-MM-01T00:00:00Z). / FR: Premier jour du mois pour le début du budget (YYYY-MM-01T00:00:00Z)."
  type        = string
}

# EN: Marked sensitive so Terraform hides the email address in CLI logs and outputs.
# FR: Marquée sensitive pour que Terraform masque l'email dans les logs et outputs.

variable "alert_email" {
  description = "EN: Email address receiving Azure Cost Management budget alerts. / FR: Adresse email recevant les alertes de budget Azure Cost Management."
  type        = string
  sensitive   = true
}

variable "tags" {
  description = "EN: Standard governance tags applied to every bootstrap resource. / FR: Tags de gouvernance standard appliqués à chaque ressource du bootstrap."
  type        = map(string)
  default = {
    Project     = "azure-enterprise-cloud-platform"
    Environment = "bootstrap"
    ManagedBy   = "terraform"
    Owner       = "SouleymaneDiallo"
  }
}