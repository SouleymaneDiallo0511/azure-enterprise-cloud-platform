variable "project_name" {
  type    = string
  default = "azent"
}

variable "environment" {
  type    = string
  default = "staging"
}

variable "location" {
  type    = string
  default = "canadacentral"
}

variable "tags" {
  type = map(string)
  default = {
    project     = "azure-enterprise-cloud-platform"
    environment = "staging"
    managed_by  = "terraform"
  }
}

variable "container_image" {
  type    = string
  default = "mcr.microsoft.com/k8se/quickstart:latest"
}