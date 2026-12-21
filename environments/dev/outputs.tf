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