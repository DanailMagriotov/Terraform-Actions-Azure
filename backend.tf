terraform {
  backend "azurerm" {
    resource_group_name  = "TaskBoard12345"     
    storage_account_name = "stterraformstatedanata" 
    container_name       = "tfstate"                
    key                  = "terraform.tfstate"      
  }
}
