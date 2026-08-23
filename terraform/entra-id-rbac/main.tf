terraform {
  required_version = ">= 1.9"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.1"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 3.9"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id                 = var.subscription_id
  resource_provider_registrations = "core"
}

# Uses the same Azure CLI session as the azurerm provider; run `az login` once for both.
provider "azuread" {}

data "azuread_client_config" "current" {}

resource "azurerm_resource_group" "this" {
  name     = "rg-${var.name_prefix}"
  location = var.location
  tags     = var.tags
}

# --- Users -----------------------------------------------------------------

resource "random_password" "user" {
  for_each = toset(var.user_display_names)

  length      = 20
  special     = true
  min_upper   = 1
  min_lower   = 1
  min_numeric = 1
  min_special = 1
}

resource "azuread_user" "this" {
  for_each = toset(var.user_display_names)

  user_principal_name = "${lower(replace(each.value, " ", "."))}@${var.tenant_domain}"
  display_name        = each.value
  password            = random_password.user[each.value].result

  force_password_change = true
}

# --- Groups ------------------------------------------------------------------
# Entra ID has a flat structure (no OUs/GPOs). Security groups are the main
# unit for assigning permissions, both in Entra ID roles and Azure RBAC.

resource "azuread_group" "cloud_admins" {
  display_name     = "${var.name_prefix}-cloud-admins"
  description      = "Members can operate (but not delete) VMs in the ${var.name_prefix} resource group"
  security_enabled = true

  owners  = [data.azuread_client_config.current.object_id]
  members = [for u in azuread_user.this : u.object_id]
}

resource "azuread_group" "readers" {
  display_name     = "${var.name_prefix}-readers"
  description      = "Read-only access to the ${var.name_prefix} resource group"
  security_enabled = true

  owners  = [data.azuread_client_config.current.object_id]
  members = [for u in azuread_user.this : u.object_id]
}

# --- Custom role -------------------------------------------------------------
# Built-in roles (Owner/Contributor/Reader) are often too broad or too narrow.
# A custom role definition lets you grant exactly the actions a group needs.

resource "azurerm_role_definition" "vm_operator" {
  name        = "${var.name_prefix}-vm-operator"
  scope       = azurerm_resource_group.this.id
  description = "Can start/restart/stop VMs and read everything, but cannot create or delete resources."

  permissions {
    actions = [
      "Microsoft.Compute/virtualMachines/start/action",
      "Microsoft.Compute/virtualMachines/restart/action",
      "Microsoft.Compute/virtualMachines/deallocate/action",
      "Microsoft.Compute/virtualMachines/read",
      "Microsoft.Resources/subscriptions/resourceGroups/read",
    ]
    not_actions = []
  }

  assignable_scopes = [
    azurerm_resource_group.this.id,
  ]
}

# --- Role assignments ---------------------------------------------------------

resource "azurerm_role_assignment" "cloud_admins_vm_operator" {
  scope              = azurerm_resource_group.this.id
  role_definition_id = azurerm_role_definition.vm_operator.role_definition_resource_id
  principal_id       = azuread_group.cloud_admins.object_id
}

resource "azurerm_role_assignment" "readers_builtin" {
  scope                = azurerm_resource_group.this.id
  role_definition_name = "Reader"
  principal_id         = azuread_group.readers.object_id
}
