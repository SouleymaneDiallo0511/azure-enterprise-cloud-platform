locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

resource "azurerm_private_dns_zone" "key_vault" {
  name                = "privatelink.vaultcore.azure.net"
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_private_dns_zone" "blob" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "kv_links" {
  private_dns_zone_name = azurerm_private_dns_zone.key_vault.name
  resource_group_name   = var.resource_group_name
  for_each = var.vnet_ids_to_link

  name                 = "link-kv-${each.key}-${var.environment}"
  virtual_network_id   = each.value
  registration_enabled = false
  tags                 = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "blob_links" {
  for_each = var.vnet_ids_to_link

  name                 = "link-blob-${each.key}-${var.environment}"
  private_dns_zone_name = azurerm_private_dns_zone.blob.name
  resource_group_name   = var.resource_group_name
  virtual_network_id   = each.value
  registration_enabled = false
  tags                 = var.tags
}

resource "azurerm_private_endpoint" "key_vault" {
  name                = "pe-${local.name_prefix}-kv"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.subnet_id
  tags                = var.tags

  private_service_connection {
    name                           = "psc-${local.name_prefix}-kv"
    private_connection_resource_id = var.key_vault_id
    subresource_names              = ["vault"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "dnsgroup-kv"
    private_dns_zone_ids = [azurerm_private_dns_zone.key_vault.id]
  }
}

resource "azurerm_private_endpoint" "blob" {
  name                = "pe-${local.name_prefix}-blob"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.subnet_id
  tags                = var.tags

  private_service_connection {
    name                           = "psc-${local.name_prefix}-blob"
    private_connection_resource_id = var.storage_account_id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "dnsgroup-blob"
    private_dns_zone_ids = [azurerm_private_dns_zone.blob.id]
  }
}