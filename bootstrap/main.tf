# ==============================================================================
# FILE / FICHIER : bootstrap/main.tf
# EN: Provisions the remote state backend (Resource Group, hardened Storage
#     Account, private Blob container) and a monthly Azure Cost Management budget.
# FR: Provisionne le backend de Remote State (Resource Group, Storage Account
#     durci, conteneur Blob privé) et un budget mensuel Azure Cost Management.
# ==============================================================================

data "azurerm_subscription" "current" {}

resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

resource "azurerm_resource_group" "tfstate" {
  name     = "rg-${var.project_name}-tfstate"
  location = var.location
  tags     = var.tags
}

# EN: Enforces HTTPS/TLS 1.2, disables public access, and enables versioning +
#     7-day soft-delete to recover from accidental state corruption or deletion.
# FR: Force HTTPS/TLS 1.2, bloque l'accès public et active le versioning +
#     soft-delete (7 jours) contre la corruption ou suppression accidentelle du state.

resource "azurerm_storage_account" "tfstate" {
  name                            = "st${var.project_name}tfstate${random_string.suffix.result}"
  resource_group_name             = azurerm_resource_group.tfstate.name
  location                        = azurerm_resource_group.tfstate.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false

  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = 7
    }

    container_delete_retention_policy {
      days = 7
    }
  }

  tags = var.tags
}

# EN: Private container holding .tfstate files (Azure uses blob leases for state locking).
# FR: Conteneur privé hébergeant les .tfstate (Azure utilise le blob lease pour le verrouillage).

resource "azurerm_storage_container" "tfstate" {
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.tfstate.id
  container_access_type = "private"
}

# EN: Free subscription-wide cost guardrail alerting at 50%/80% actual and 100% forecasted spend.
# FR: Garde-fou de coût gratuit alertant à 50 % / 80 % du réel et 100 % du prévisionnel.

resource "azurerm_consumption_budget_subscription" "cost_guardrail" {
  name            = "budget-${var.project_name}-monthly"
  subscription_id = data.azurerm_subscription.current.id
  amount          = var.budget_amount
  time_grain      = "Monthly"

  time_period {
    start_date = var.budget_start_date
  }

  notification {
    enabled        = true
    threshold      = 50.0
    operator       = "GreaterThan"
    threshold_type = "Actual"
    contact_emails = [var.alert_email]
  }

  notification {
    enabled        = true
    threshold      = 80.0
    operator       = "GreaterThan"
    threshold_type = "Actual"
    contact_emails = [var.alert_email]
  }

  notification {
    enabled        = true
    threshold      = 100.0
    operator       = "GreaterThan"
    threshold_type = "Forecasted"
    contact_emails = [var.alert_email]
  }
}