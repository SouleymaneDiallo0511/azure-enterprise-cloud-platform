# EN/FR: Common naming and location inputs for Hub-and-Spoke networking.
variable "project_name" {
  type        = string
  description = "Short project prefix used in resource names."
}

variable "environment" {
  type        = string
  description = "Target environment name (e.g., dev)."
}

variable "location" {
  type        = string
  description = "Azure region for networking resources."
}

variable "resource_group_name" {
  type        = string
  description = "Resource group hosting the Hub and Spoke VNets."
}

variable "hub_vnet_address_space" {
  type        = list(string)
  default     = ["10.10.0.0/16"]
  description = "CIDR blocks for the Hub VNet."
}

variable "spoke_vnet_address_space" {
  type        = list(string)
  default     = ["10.20.0.0/16"]
  description = "CIDR blocks for the Spoke workload VNet."
}

variable "hub_shared_subnet_prefix" {
  type        = string
  default     = "10.10.1.0/24"
  description = "Subnet CIDR for shared Hub services."
}

variable "spoke_aca_subnet_prefix" {
  type        = string
  default     = "10.20.0.0/23"
  description = "Subnet CIDR delegated to Azure Container Apps."
}

variable "spoke_pe_subnet_prefix" {
  type        = string
  default     = "10.20.3.0/24"
  description = "Subnet CIDR for Private Endpoints."
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Mandatory governance tags."
}