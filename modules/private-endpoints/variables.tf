variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "vnet_ids_to_link" {
  type = map(string)
}

variable "key_vault_id" {
  type = string
}

variable "storage_account_id" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}