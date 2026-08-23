terraform {
  required_version = ">= 1.9"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.1"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id                 = var.subscription_id
  resource_provider_registrations = "core"
}

data "azurerm_subscription" "current" {}

resource "azurerm_resource_group" "demo" {
  name     = "rg-${var.name_prefix}-demo"
  location = var.location
  tags     = var.tags
}

# --- Management Groups (optional) --------------------------------------------
# Requires "elevated access" (a Global Administrator temporarily grants themselves
# User Access Administrator at the tenant root scope). Most sandbox subscriptions
# won't have this by default, hence off unless you opt in. See README.

resource "azurerm_management_group" "root" {
  count = var.create_management_groups ? 1 : 0

  display_name = "${var.name_prefix}-root"
}

resource "azurerm_management_group" "landing_zones" {
  count = var.create_management_groups ? 1 : 0

  display_name               = "${var.name_prefix}-landing-zones"
  parent_management_group_id = azurerm_management_group.root[0].id
}

# --- Resource lock -------------------------------------------------------------

resource "azurerm_management_lock" "demo_cannot_delete" {
  name       = "lock-cannot-delete"
  scope      = azurerm_resource_group.demo.id
  lock_level = "CanNotDelete"
  notes      = "Prevents accidental deletion of the demo resource group; does not block updates."
}

# --- Custom policy: require a CostCenter tag -----------------------------------

resource "azurerm_policy_definition" "require_costcenter_tag" {
  name         = "${var.name_prefix}-require-costcenter-tag"
  policy_type  = "Custom"
  mode         = "Indexed" # only evaluates resource types that support tags/location
  display_name = "Require a CostCenter tag"
  description  = "Denies creation of taggable resources that are missing the CostCenter tag."

  policy_rule = jsonencode({
    if = {
      field  = "tags['CostCenter']"
      exists = "false"
    }
    then = {
      effect = "deny"
    }
  })
}

resource "azurerm_resource_group_policy_assignment" "require_costcenter_tag" {
  name                 = "${var.name_prefix}-require-costcenter"
  resource_group_id    = azurerm_resource_group.demo.id
  policy_definition_id = azurerm_policy_definition.require_costcenter_tag.id
  description          = "Enforces the CostCenter tag on new resources in ${azurerm_resource_group.demo.name}."
}

# --- Built-in policy: allowed locations ----------------------------------------

data "azurerm_policy_definition_built_in" "allowed_locations" {
  display_name = "Allowed locations"
}

resource "azurerm_resource_group_policy_assignment" "allowed_locations" {
  name                 = "${var.name_prefix}-allowed-locations"
  resource_group_id    = azurerm_resource_group.demo.id
  policy_definition_id = data.azurerm_policy_definition_built_in.allowed_locations.id
  description          = "Restricts new resources in ${azurerm_resource_group.demo.name} to approved regions."

  parameters = jsonencode({
    listOfAllowedLocations = {
      value = var.allowed_locations
    }
  })
}

# --- Budget & cost alerting -----------------------------------------------------

resource "azurerm_consumption_budget_subscription" "monthly" {
  name            = "${var.name_prefix}-monthly-budget"
  subscription_id = data.azurerm_subscription.current.id

  amount     = var.monthly_budget_amount
  time_grain = "Monthly"

  time_period {
    start_date = var.budget_start_date
  }

  notification {
    enabled        = true
    threshold      = 80
    operator       = "GreaterThan"
    contact_emails = var.budget_alert_emails
  }

  notification {
    enabled        = true
    threshold      = 100
    operator       = "GreaterThanOrEqualTo"
    contact_emails = var.budget_alert_emails
  }
}
