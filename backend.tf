terraform {
  backend "azurerm" {
    resource_group_name = "TaskboardStorageRG"
    storage_account_name = "sttaskboarddanata"
    container_name       = "tfstate"
    key                  = "terraform.tfstate"
  }
}
