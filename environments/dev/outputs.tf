output "network_resource_group_name" {
  value = azurerm_resource_group.network.name
}

output "hub_vnet_id" {
  value = module.networking.hub_vnet_id
}

output "spoke_vnet_id" {
  value = module.networking.spoke_vnet_id
}

output "spoke_aca_subnet_id" {
  value = module.networking.spoke_aca_subnet_id
}

output "spoke_pe_subnet_id" {
  value = module.networking.spoke_pe_subnet_id
}

output "compute_resource_group_name" {
  value = azurerm_resource_group.compute.name
}

output "container_app_fqdn" {
  value = module.compute.container_app_fqdn
}