terraform {
  backend "azurerm" {
    resource_group_name  = "rg-azent-tfstate"
    storage_account_name = "stazenttfstatet372q9"
    container_name       = "tfstate"
    key                  = "staging.terraform.tfstate"
    use_oidc             = true
  }
}