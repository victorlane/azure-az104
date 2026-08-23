# --- Management group hierarchy (optional) -----------------------------------
# Mirrors (in miniature) the Cloud Adoption Framework shape: a root group for the
# organization, "platform" for shared hub services, "landing-zones" for workloads.
# Requires elevated access at tenant root scope; see README.

resource "azurerm_management_group" "root" {
  count = var.create_management_groups ? 1 : 0

  display_name = "${var.workload}-root"
}

resource "azurerm_management_group" "platform" {
  count = var.create_management_groups ? 1 : 0

  display_name               = "${var.workload}-platform"
  parent_management_group_id = azurerm_management_group.root[0].id
}

resource "azurerm_management_group" "landing_zones" {
  count = var.create_management_groups ? 1 : 0

  display_name               = "${var.workload}-landing-zones"
  parent_management_group_id = azurerm_management_group.root[0].id
}

# In a real multi-subscription estate, "platform" and "landing-zones" would each
# hold their own subscriptions. With just one subscription available here, we
# park it under landing-zones: the workload this Terraform config represents.
resource "azurerm_management_group_subscription_association" "this" {
  count = var.create_management_groups ? 1 : 0

  management_group_id = azurerm_management_group.landing_zones[0].id
  subscription_id     = data.azurerm_subscription.current.id
}

# --- Policy: enforced regardless of whether management groups are in use -------

resource "azurerm_policy_definition" "require_costcenter_tag" {
  name         = "${var.workload}-require-costcenter-tag"
  policy_type  = "Custom"
  mode         = "Indexed"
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

resource "azurerm_subscription_policy_assignment" "require_costcenter_tag" {
  name                 = "${var.workload}-require-costcenter"
  subscription_id      = data.azurerm_subscription.current.id
  policy_definition_id = azurerm_policy_definition.require_costcenter_tag.id
  description          = "Enforces the CostCenter tag across the subscription."

  # The hub/spoke resource groups created by this config are exempt: they're the
  # landing zone skeleton itself, tagged separately below via local.common_tags.
  not_scopes = [
    azurerm_resource_group.hub.id,
    azurerm_resource_group.spoke.id,
  ]
}

data "azurerm_policy_definition_built_in" "allowed_locations" {
  display_name = "Allowed locations"
}

resource "azurerm_subscription_policy_assignment" "allowed_locations" {
  name                 = "${var.workload}-allowed-locations"
  subscription_id      = data.azurerm_subscription.current.id
  policy_definition_id = data.azurerm_policy_definition_built_in.allowed_locations.id
  description          = "Restricts new resources in this subscription to approved regions."

  parameters = jsonencode({
    listOfAllowedLocations = {
      value = var.allowed_locations
    }
  })
}

# --- Resource locks: protect the landing zone skeleton itself -------------------

resource "azurerm_management_lock" "hub" {
  name       = "lock-cannot-delete"
  scope      = azurerm_resource_group.hub.id
  lock_level = "CanNotDelete"
  notes      = "Protects shared hub networking/security services from accidental deletion."
}

resource "azurerm_management_lock" "spoke" {
  name       = "lock-cannot-delete"
  scope      = azurerm_resource_group.spoke.id
  lock_level = "CanNotDelete"
  notes      = "Protects the landing zone workload resource group from accidental deletion."
}

# --- Cost management -------------------------------------------------------------

resource "azurerm_consumption_budget_subscription" "monthly" {
  name            = "${var.workload}-monthly-budget"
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
