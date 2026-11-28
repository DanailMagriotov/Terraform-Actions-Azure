terraform {
  backend "azurerm" {     
    storage_account_name = "TaskBoard12345" 
    container_name       = "tfstate"                
    key                  = "terraform.tfstate"      
  }
}
