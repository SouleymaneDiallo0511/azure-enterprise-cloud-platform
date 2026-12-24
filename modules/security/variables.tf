variable "project_name" {
  type        = string
  description = "Short project prefix used in resource names."
}

variable "environment" {
  type        = string
  description = "Target environment name."
}

variable "location" {
  type        = string
  description = "Azure region for security resources."
}

variable "resource_group_name" {
  type        = string
  description = "Resource group hosting security resources."
}

variable "tenant_id" {
  type        = string
  description = "Microsoft Entra ID tenant ID."
}

variable "allowed_locations" {
  type        = list(string)
  default     = ["canadacentral", "canadaeast"]
  description = "Allowed Azure regions enforced by policy."
}

variable "mandatory_tag_names" {
  type        = list(string)
  default     = ["project", "environment", "managed_by"]
  description = "Tag keys required by Azure Policy."
}

variable "key_vault_sku_name" {
  type        = string
  default     = "standard"
  description = "Key Vault SKU name."
}

variable "soft_delete_retention_days" {
  type        = number
  default     = 7
  description = "Soft delete retention period in days."
}

variable "public_network_access_enabled" {
  type        = bool
  default     = false
  description = "Controls public network access on Key Vault."
}

variable "key_vault_network_bypass" {
  type        = string
  default     = "AzureServices"
  description = "Bypass setting for Key Vault firewall."
}

variable "key_vault_default_action" {
  type        = string
  default     = "Deny"
  description = "Default network ACL action for Key Vault."
}

variable "key_vault_allowed_subnet_ids" {
  type        = list(string)
  default     = []
  description = "Subnet IDs allowed through Key Vault firewall."
}

variable "key_vault_admin_object_ids" {
  type        = list(string)
  default     = []
  description = "Entra ID object IDs assigned Key Vault Administrator."
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Governance tags applied to resources."
}