data "azurerm_client_config" "current" {}

data "azurerm_storage_account" "tfstate" {
  name                = "stazenttfstatet372q9"
  resource_group_name = "rg-azent-tfstate"
}

resource "azurerm_resource_group" "network" {
  name     = "rg-${var.project_name}-network-${var.environment}"
  location = var.location
  tags     = var.tags
}

resource "azurerm_resource_group" "security" {
  name     = "rg-${var.project_name}-security-${var.environment}"
  location = var.location
  tags     = var.tags
}

resource "azurerm_resource_group" "private_endpoints" {
  name     = "rg-${var.project_name}-pe-${var.environment}"
  location = var.location
  tags     = var.tags
}

module "networking" {
  source = "../../modules/networking"

  project_name        = var.project_name
  environment         = var.environment
  location            = azurerm_resource_group.network.location
  resource_group_name = azurerm_resource_group.network.name
  tags                = var.tags
}

module "security" {
  source = "../../modules/security"

  project_name        = var.project_name
  environment         = var.environment
  location            = azurerm_resource_group.security.location
  resource_group_name = azurerm_resource_group.security.name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  tags                = var.tags
}

module "private_endpoints" {
  source = "../../modules/private-endpoints"

  project_name        = var.project_name
  environment         = var.environment
  location            = azurerm_resource_group.private_endpoints.location
  resource_group_name = azurerm_resource_group.private_endpoints.name
  subnet_id           = module.networking.spoke_pe_subnet_id
  vnet_ids_to_link = {
    hub   = module.networking.hub_vnet_id
    spoke = module.networking.spoke_vnet_id
  }
  key_vault_id       = module.security.key_vault_id
  storage_account_id = data.azurerm_storage_account.tfstate.id
  tags               = var.tags
}

resource "azurerm_resource_group" "compute" {
  name     = "rg-${var.project_name}-compute-${var.environment}"
  location = var.location
  tags     = var.tags
}

module "compute" {
  source = "../../modules/compute"

  project_name              = var.project_name
  environment               = var.environment
  location                  = var.location
  resource_group_name       = azurerm_resource_group.compute.name
  tags                      = var.tags
  subnet_id                 = module.networking.spoke_aca_subnet_id
  user_assigned_identity_id = module.security.workload_identity_id
  container_image           = var.container_image
}