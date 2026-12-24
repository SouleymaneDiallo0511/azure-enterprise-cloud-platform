output "key_vault_private_endpoint_ip" {
  value = azurerm_private_endpoint.key_vault.private_service_connection[0].private_ip_address
}

output "blob_private_endpoint_ip" {
  value = azurerm_private_endpoint.blob.private_service_connection[0].private_ip_address
}