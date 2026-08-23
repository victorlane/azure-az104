# A minimal identity layer: one group for platform operators, with a custom role
# scoped to the whole landing zone (both resource groups) rather than Owner/Contributor.

resource "azuread_group" "platform_admins" {
  display_name     = "${var.workload}-platform-admins"
  description      = "Operators of the ${var.workload} landing zone's shared platform resources"
  security_enabled = true

  owners  = [data.azurerm_client_config.current.object_id]
  members = var.admin_group_members
}

resource "azurerm_role_definition" "landing_zone_operator" {
  name        = "${var.workload}-landing-zone-operator"
  scope       = azurerm_resource_group.hub.id
  description = "Can operate compute/network resources across the landing zone without deleting governance objects (locks, policy) or managing RBAC."

  permissions {
    actions = [
      "Microsoft.Compute/*/read",
      "Microsoft.Compute/virtualMachines/start/action",
      "Microsoft.Compute/virtualMachines/restart/action",
      "Microsoft.Compute/virtualMachines/deallocate/action",
      "Microsoft.Network/*/read",
      "Microsoft.Network/networkInterfaces/*/action",
      "Microsoft.Resources/subscriptions/resourceGroups/read",
      "Microsoft.Insights/*/read",
    ]
    not_actions = []
  }

  assignable_scopes = [
    azurerm_resource_group.hub.id,
    azurerm_resource_group.spoke.id,
  ]
}

resource "azurerm_role_assignment" "platform_admins_hub" {
  scope              = azurerm_resource_group.hub.id
  role_definition_id = azurerm_role_definition.landing_zone_operator.role_definition_resource_id
  principal_id       = azuread_group.platform_admins.object_id
}

resource "azurerm_role_assignment" "platform_admins_spoke" {
  scope              = azurerm_resource_group.spoke.id
  role_definition_id = azurerm_role_definition.landing_zone_operator.role_definition_resource_id
  principal_id       = azuread_group.platform_admins.object_id
}
