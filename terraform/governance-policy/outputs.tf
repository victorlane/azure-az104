output "demo_resource_group_id" {
  description = "Resource ID of the locked, policy-governed demo resource group"
  value       = azurerm_resource_group.demo.id
}

output "costcenter_policy_definition_id" {
  description = "ID of the custom 'require CostCenter tag' policy definition"
  value       = azurerm_policy_definition.require_costcenter_tag.id
}

output "management_group_ids" {
  description = "IDs of the created management groups (empty if create_management_groups = false)"
  value = var.create_management_groups ? {
    root          = azurerm_management_group.root[0].id
    landing_zones = azurerm_management_group.landing_zones[0].id
  } : {}
}

output "budget_name" {
  description = "Name of the subscription budget"
  value       = azurerm_consumption_budget_subscription.monthly.name
}
