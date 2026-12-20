# ==============================================================================
# FILE / FICHIER : bootstrap/outputs.tf
# EN: Exports the values needed to configure the remote backend and GitHub OIDC.
# FR: Exporte les valeurs nécessaires pour configurer le backend distant et GitHub OIDC.
# ==============================================================================

output "tfstate_resource_group_name" {
  description = "EN: Name of the Remote State Resource Group. / FR: Nom du Resource Group du Remote State."
  value       = azurerm_resource_group.tfstate.name
}

output "tfstate_storage_account_name" {
  description = "EN: Globally unique name of the Remote State Storage Account. / FR: Nom unique mondial du Storage Account du Remote State."
  value       = azurerm_storage_account.tfstate.name
}

output "tfstate_container_name" {
  description = "EN: Name of the Blob container for state files. / FR: Nom du conteneur Blob pour les fichiers d'état."
  value       = azurerm_storage_container.tfstate.name
}

output "subscription_id" {
  description = "EN: Target Azure Subscription ID. / FR: ID de l'abonnement Azure cible."
  value       = data.azurerm_subscription.current.subscription_id
}