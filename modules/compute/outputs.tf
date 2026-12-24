output "container_app_environment_id" {
  value = azurerm_container_app_environment.main.id
}

output "container_app_id" {
  value = azurerm_container_app.web.id
}

output "container_app_fqdn" {
  value = azurerm_container_app.web.ingress[0].fqdn
}