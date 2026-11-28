terraform {
  backend "azurerm" {
    storage_account_name = "sttaskboarddanata"
    container_name       = "tfstate"
    key                  = "terraform.tfstate"
    use_azuread_auth     = true
  }
}
