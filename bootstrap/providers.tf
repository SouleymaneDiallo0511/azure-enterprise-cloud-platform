# ==============================================================================
# FILE / FICHIER : bootstrap/providers.tf
# EN: Configures Terraform CLI version, required providers, and the AzureRM
#     provider. Uses a local backend intentionally for the initial bootstrap.
# FR: Configure la version de Terraform, les providers requis et le provider
#     AzureRM. Utilise volontairement un backend local pour ce bootstrap initial.
# ==============================================================================

terraform {
  required_version = ">= 1.6.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }

    # EN: Generates a short random suffix so the Storage Account name is globally unique.
    # FR: Génère un suffixe aléatoire court afin que le nom du Storage Account soit unique au monde.

    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

# EN: Allows deleting non-empty resource groups if you ever tear down the bootstrap.
# FR: Autorise la suppression de groupes de ressources non vides si tu détruis un jour le bootstrap.

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
}