terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "=5.0.0"
    }
  }
  backend "azurerm" {
    resource_group_name = "TaskboardStorageRG"
    storage_account_name = "sttaskboarddanata"
    container_name       = "tfstate"
    key                  = "terraform.tfstate"
  }
}

provider "azurerm" {
  features {}
}

resource "random_integer" "ri" {
  min = 10000
  max = 99999
}

resource "azurerm_resource_group" "randomrg" {
  name     = var.resource_group_name
  location = var.resource_group_location
}

resource "azurerm_service_plan" "svcplan" {
  name                = var.app_service_plan_name
  resource_group_name = azurerm_resource_group.randomrg.name
  location            = azurerm_resource_group.randomrg.location
  os_type             = "Linux"
  sku_name            = "F1"
}

resource "azurerm_linux_web_app" "alwa" {
  name                = var.app_service_name
  resource_group_name = azurerm_resource_group.randomrg.name
  location            = azurerm_service_plan.svcplan.location
  service_plan_id     = azurerm_service_plan.svcplan.id

  site_config {
    application_stack {
      dotnet_version = "6.0"
    }
    always_on = false
  }

  connection_string {
    name  = "DefaultConnection"
    type  = "SQLAzure"
    value = "Data Source=tcp:${azurerm_mssql_server.server.fully_qualified_domain_name},1433;Initial Catalog=${azurerm_mssql_database.database.name};User ID=${azurerm_mssql_server.server.administrator_login};Password=${azurerm_mssql_server.server.administrator_login_password};Trusted_Connection=False; MultipleActiveResultSets=True;"
  }
}

resource "azurerm_app_service_source_control" "repo" {
  app_id                 = azurerm_linux_web_app.alwa.id
  repo_url               = var.github_repo_url
  branch                 = "main"
  use_manual_integration = true
}

resource "azurerm_mssql_server" "server" {
  name                         = var.mssql_server_name
  resource_group_name          = azurerm_resource_group.randomrg.name
  location                     = azurerm_resource_group.randomrg.location
  version                      = "12.0"
  administrator_login          = var.mssql_administrator_login_name
  administrator_login_password = var.mssql_administrator_password
  minimum_tls_version          = "1.2"
}

resource "azurerm_mssql_database" "database" {
  name                 = var.mssql_database_name
  server_id            = azurerm_mssql_server.server.id
  collation            = "SQL_Latin1_General_CP1_CI_AS"
  max_size_gb          = 2
  license_type         = "LicenseIncluded"
  sku_name             = "S0"
  zone_redundant       = false
  storage_account_type = "Local"

  lifecycle {
    prevent_destroy = false
  }
}

resource "azurerm_mssql_firewall_rule" "fwrule" {
  name             = var.firewall_rule_name
  server_id        = azurerm_mssql_server.server.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}