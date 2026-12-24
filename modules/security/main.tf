data "azurerm_subscription" "current" {}

resource "azurerm_user_assigned_identity" "workload" {
  name                = "id-${var.project_name}-workload-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_key_vault" "main" {
  name = substr("kv-${replace(var.project_name, "-", "")}-${var.environment}-${random_string.kv_suffix.result}", 0, 24)
  location                        = var.location
  resource_group_name             = var.resource_group_name
  tenant_id                       = var.tenant_id
  sku_name                        = var.key_vault_sku_name
  soft_delete_retention_days      = var.soft_delete_retention_days
  purge_protection_enabled        = true
  rbac_authorization_enabled      = true
  public_network_access_enabled   = var.public_network_access_enabled
  enabled_for_disk_encryption     = true
  enabled_for_deployment          = false
  enabled_for_template_deployment = false
  tags                            = var.tags

  network_acls {
    bypass                     = var.key_vault_network_bypass
    default_action             = var.key_vault_default_action
    virtual_network_subnet_ids = var.key_vault_allowed_subnet_ids
  }
}

resource "random_string" "kv_suffix" {
  length  = 5
  special = false
  upper   = false
}

resource "azurerm_role_assignment" "workload_kv_secrets_user" {
  scope                = azurerm_key_vault.main.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.workload.principal_id
}

resource "azurerm_role_assignment" "kv_admins" {
  for_each = toset(var.key_vault_admin_object_ids)

  scope                = azurerm_key_vault.main.id
  role_definition_name = "Key Vault Administrator"
  principal_id         = each.value
}

resource "azurerm_policy_definition" "allowed_locations" {
  name         = "pol-${var.project_name}-allowed-locations-${var.environment}"
  policy_type  = "Custom"
  mode         = "Indexed"
  display_name = "Allowed Locations (${var.environment})"

  policy_rule = jsonencode({
    if = {
      allOf = [
        {
          field = "location"
          notIn = var.allowed_locations
        },
        {
          field     = "location"
          notEquals = "global"
        }
      ]
    }
    then = {
      effect = "deny"
    }
  })
}

resource "azurerm_subscription_policy_assignment" "allowed_locations" {
  name                 = "pa-${var.project_name}-loc-${var.environment}"
  subscription_id      = data.azurerm_subscription.current.id
  policy_definition_id = azurerm_policy_definition.allowed_locations.id
  display_name         = "Enforce Allowed Locations"
}

resource "azurerm_policy_definition" "require_tags" {
  name         = "pol-${var.project_name}-require-tags-${var.environment}"
  policy_type  = "Custom"
  mode         = "Indexed"
  display_name = "Require Mandatory Tags (${var.environment})"

  policy_rule = jsonencode({
    if = {
      anyOf = [
        for tag in var.mandatory_tag_names : {
          field  = "tags[${tag}]"
          exists = "false"
        }
      ]
    }
    then = {
      effect = "deny"
    }
  })
}

resource "azurerm_subscription_policy_assignment" "require_tags" {
  name                 = "pa-${var.project_name}-tags-${var.environment}"
  subscription_id      = data.azurerm_subscription.current.id
  policy_definition_id = azurerm_policy_definition.require_tags.id
  display_name         = "Enforce Mandatory Tags"
}