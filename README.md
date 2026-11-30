# TaskBoard Web App — Azure Infrastructure & CI/CD Pipeline

[![Terraform Plan, Apply and Destroy](https://github.com/DanailMagriotov/TaskBoardWebbApp/actions/workflows/terraform.yml/badge.svg)](https://github.com/DanailMagriotov/TaskBoardWebbApp/actions)
![Azure](https://img.shields.io/badge/Azure-Spain%20Central-0078D4?logo=microsoftazure&logoColor=white)
![Terraform](https://img.shields.io/badge/Terraform-IaC-7B42BC?logo=terraform&logoColor=white)
![.NET](https://img.shields.io/badge/.NET-ASP.NET%20Core-512BD4?logo=dotnet&logoColor=white)

> **Note:** Update the workflow badge filename (`terraform.yml`) above to match the exact `.yml` filename inside `.github/workflows/`.

This repository contains the **TaskBoard** web application (`TaskBoard.sln`) built with **ASP.NET Core**, alongside an automated GitHub Actions CI/CD pipeline for provisioning, validating, and tearing down cloud infrastructure in **Microsoft Azure** using **Terraform**.

---

## 📋 Table of Contents
- [Pipeline Workflow Diagram](#-pipeline-workflow-diagram)
- [Architecture & Resources](#-architecture--resources)
- [How the Workflow Works](#-how-the-workflow-works)
- [Required GitHub Secrets](#-required-github-secrets)
- [Environment Variables](#-environment-variables)
- [Running the App Locally](#-running-the-app-locally)
- [Triggering the CI/CD Pipeline](#-triggering-the-cicd-pipeline)

---

## 📊 Pipeline Workflow Diagram

```mermaid
flowchart LR
    A([Push / PR to main]) --> B[Job 1: terraform-sc<br/>Create Storage Account & tfstate Container]
    B --> C[Job 2: terraform-plan<br/>Wait 40s, Init & Upload tfplan Artifact]
    C --> D[Job 3: terraform-apply<br/>Download Artifact & Provision Azure Resources]
    D --> E[Job 4: terraform-destroy<br/>Destroy Infra & Delete Storage RG]
```

---

## 🏗 Architecture & Resources

When triggered, the pipeline provisions the following resources in Azure (**Spain Central** region):

1. **Terraform Remote State Backend (in `TaskboardStorageRG` Resource Group):**
   - **Storage Account:** `sttaskboarddanata` (Standard LRS, TLS 1.2 enforced, public blob access disabled)
   - **Blob Container:** `tfstate` (stores the remote Terraform state file)

2. **Application Infrastructure (in `TaskBoard` Resource Group):**
   - **App Service Plan:** `FreePlan`
   - **Web App (App Service):** `TaskBoardDanata` (linked to `DanailMagriotov/TaskBoardWebbApp`)
   - **Azure SQL Server:** `danataserver`
   - **Azure SQL Database:** `DanatasDB`
   - **SQL Firewall Rule:** `Zashtita`

---

## ⚙️ How the Workflow Works

The **`Terraform Plan, Apply and Destroy`** workflow runs automatically on every `push` or `pull_request` to the `main` branch and executes 4 sequential jobs:

1. **`terraform-sc` (Create storage container in Azure)**
   - Authenticates to Azure using Azure CLI (`azure/login@v2`).
   - Creates the `TaskboardStorageRG` resource group, the `sttaskboarddanata` storage account, and the `tfstate` blob container to store the remote Terraform state.

2. **`terraform-plan` (Terraform Plan)**
   - Waits 40 seconds (`sleep 40`) to ensure the storage container is fully initialized.
   - Initializes Terraform (`terraform init`) and generates an execution plan (`terraform plan -out=tfplan`).
   - Uploads the generated plan as a GitHub Artifact (`tfplan`) for the next job.

3. **`terraform-apply` (Terraform Apply)**
   - Downloads the `tfplan` artifact.
   - Applies the execution plan to provision all defined Azure resources (`terraform apply -auto-approve tfplan`).

4. **`terraform-destroy` (Terraform Destroy)**
   - Automatically tears down all provisioned application infrastructure (`terraform destroy -auto-approve`) to prevent unnecessary Azure costs.
   - Deletes the `TaskboardStorageRG` resource group along with the remote state container.

---

## 🔐 Required GitHub Secrets

To run this pipeline successfully, configure the following secrets under **Settings → Secrets and variables → Actions** in your GitHub repository:

| Secret Name | Description |
| :--- | :--- |
| `AZURE_CREDENTIALS` | JSON object containing Service Principal credentials (used by `azure/login@v2`) |
| `AZURE_CLIENT_ID` | Application (client) ID of the Azure Service Principal |
| `AZURE_CLIENT_SECRET` | Client secret value of the Azure Service Principal |
| `AZURE_SUBSCRIPTION_ID` | Target Azure Subscription ID |
| `AZURE_TENANT_ID` | Azure Active Directory / Entra ID Tenant ID |
| `MSSQL_ADMINISTRATOR_LOGIN_NAME` | Administrator username for the Azure SQL Server |
| `MSSQL_ADMINISTRATOR_PASSWORD` | Administrator password for the Azure SQL Server |

---

## 🔧 Environment Variables

The workflow passes the following environment variables directly into Terraform (`TF_VAR_*`):

```yaml
TF_VAR_resource_group_name: "TaskBoard"
TF_VAR_resource_group_location: "Spain Central"
TF_VAR_app_service_plan_name: "FreePlan"
TF_VAR_app_service_name: "TaskBoardDanata"
TF_VAR_mssql_server_name: "danataserver"
TF_VAR_mssql_database_name: "DanatasDB"
TF_VAR_firewall_rule_name: "Zashtita"
TF_VAR_github_repo_url: "https://github.com/DanailMagriotov/TaskBoardWebbApp"
```

---

## 💻 Running the App Locally

### Prerequisites
- [.NET SDK](https://dotnet.microsoft.com/download) (compatible with the target framework in `TaskBoard.WebApp`)
- SQL Server / LocalDB or SQL Server Express

### Steps
1. **Clone the repository:**
   ```bash
   git clone https://github.com/DanailMagriotov/TaskBoardWebbApp.git
   cd TaskBoardWebbApp
   ```

2. **Configure the database connection:**
   - Open `TaskBoard.WebApp/appsettings.json` and update `DefaultConnection` to point to your local SQL Server instance if needed.

3. **Restore dependencies and apply EF Core migrations:**
   ```bash
   dotnet restore TaskBoard.sln
   dotnet ef database update --project TaskBoard.Data --startup-project TaskBoard.WebApp
   ```

4. **Run the web application:**
   ```bash
   dotnet run --project TaskBoard.WebApp
   ```

---

## 🚀 Triggering the CI/CD Pipeline

1. Ensure all **GitHub Secrets** listed above are configured in your repository settings.
2. Push changes or open a pull request against the `main` branch:
   ```bash
   git add .
   git commit -m "Trigger Terraform CI/CD pipeline"
   git push origin main
   ```
3. Monitor the execution of all 4 jobs under the **Actions** tab in GitHub.
