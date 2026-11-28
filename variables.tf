variable "resource_group_name" {
  type        = string
  description = "Resource group name in Azure"
}

variable "resource_group_location" {
  type        = string
  description = "Resource group location"
}

variable "app_service_plan_name" {
  type        = string
  description = "Service plan name"
}

variable "app_service_name" {
  type        = string
  description = "Service name"
}

variable "mssql_server_name" {
  type        = string
  description = "MSSQL server name"
}

variable "mssql_database_name" {
  type        = string
  description = "MSSQL DB name"
}

variable "mssql_administrator_login_name" {
  type        = string
  description = "Admin username"
}

variable "mssql_administrator_password" {
  type        = string
  description = "Admin password"
  sensitive = true
}
variable "firewall_rule_name" {
  type        = string
  description = "Firewall rule name"
}

variable "github_repo_url" {
  type        = string
  description = "GitHub repository URL"
}