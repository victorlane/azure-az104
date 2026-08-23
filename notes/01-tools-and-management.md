[← Back to home](../README.md)

# Azure Tools and Management

Azure offers several ways to manage and configure resources.

## Azure Portal

- Web-based interface for managing Azure resources
- Dashboards for monitoring and quick access to frequently used resources
- Marketplace for deploying ARM/Bicep templates
- Resource visualizer for insight into dependencies between resources
- Cost Management for budget tracking and cost control
- **preview.portal.azure.com**: preview portal for new features, also usable as a backup if portal.azure.com is unreachable or slow. Preview features are **not suitable for production**.

## Azure Cloud Shell

- Browser-based shell (Bash or PowerShell)
- **Requirements:**
  - Resource Group
  - Storage Account (for persistent storage of files and scripts)
  - Azure File Share (for the home directory)
- **Characteristics:**
  - Automatically authenticated with your Azure account
  - Times out after 20 minutes of inactivity
  - 5GB persistent storage in `$HOME`
  - Can be opened from the portal, shell.azure.com, or VS Code

## Azure CLI

- Cross-platform command line interface (Windows, macOS, Linux)
- **Structure:** `az <group> <subgroup> <command> <parameters>`
  - Example: `az vm create --name myVM --resource-group myRG`
- **Useful commands:**
  - `az find`: search for commands and examples
  - `az account list`: show available subscriptions
  - `az account set --subscription <name>`: switch subscription
  - `az login`: authenticate
  - `az configure`: set defaults (subscription, resource group, location)
- **Output formats:** JSON (default), table, tsv, yaml
- Supports JMESPath queries for filtering output

## Azure PowerShell

- **Cmdlet structure:** Verb-Noun convention (`Get-AzVM`, `New-AzResourceGroup`)
- **Modules organized per Azure service:**
  - `Az.Accounts`: authentication and subscription management
  - `Az.Resources`: resource groups, deployments, policies
  - `Az.Storage`: storage accounts and blobs
  - `Az.Compute`: virtual machines, disks, availability sets
- **Module management:**
  - `Get-Module`: show loaded modules
  - `Install-Module Az`: install the full Azure PowerShell module
  - `Import-Module Az.Compute`: load a specific module
- **Useful cmdlets:**
  - `Connect-AzAccount`: authenticate
  - `Get-AzContext`: show current context (subscription, tenant)
  - `Set-AzContext`: switch subscription/context
  - `Get-AzSubscription`: list subscriptions

## Infrastructure as Code

- **ARM Templates / Bicep**: see [Compute and Deployment](04-compute-and-deployment.md#arm-templates-and-bicep)
- **Terraform**: not officially part of AZ-104, but the [examples in this repo](../terraform/README.md) exist to practice the concepts hands-on via the `azurerm`/`azuread` providers.

## Azure Mobile App

- Basic monitoring and alerting on the go
- Resource status checking
- Basic troubleshooting and restart functionality
- Push notifications for critical events

## REST APIs and SDKs

- Direct API calls for custom integrations
- SDKs available for .NET, Java, Python, Node.js, Go
- OpenAPI specifications for all Azure services
- Service Principal / Workload Identity authentication for automated workflows

## Subscription Management

- **Tenant:** the top-level container (Entra ID directory)
- **Subscriptions:** logical and financial separation within a tenant
  - Each subscription has its own billing and resource limits
  - Resources **cannot** communicate across subscriptions without explicit configuration (peering, private link, etc.)
  - RBAC is applied at the subscription level (and inherits downward)
