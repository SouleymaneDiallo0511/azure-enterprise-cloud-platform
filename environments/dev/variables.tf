variable "project_name" {
  type    = string
  default = "azent"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "location" {
  type    = string
  default = "canadacentral"
}

variable "tags" {
  type = map(string)
  default = {
    project     = "azure-enterprise-cloud-platform"
    environment = "dev"
    managed_by  = "terraform"
  }
}