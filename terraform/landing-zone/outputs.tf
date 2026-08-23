output "hub_resource_group" {
  description = "Name of the hub (shared platform) resource group"
  value       = azurerm_resource_group.hub.name
}

output "spoke_resource_group" {
  description = "Name of the spoke (landing zone workload) resource group"
  value       = azurerm_resource_group.spoke.name
}

output "hub_vnet_id" {
  description = "Resource ID of the hub VNet"
  value       = azurerm_virtual_network.hub.id
}

output "spoke_vnet_id" {
  description = "Resource ID of the spoke VNet"
  value       = azurerm_virtual_network.spoke.id
}

output "firewall_private_ip" {
  description = "Private IP of Azure Firewall, if enabled (null otherwise)"
  value       = local.firewall_private_ip
}

output "key_vault_uri" {
  description = "URI of the central Key Vault"
  value       = azurerm_key_vault.this.vault_uri
}

output "log_analytics_workspace_id" {
  description = "Resource ID of the central Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.this.id
}

output "storage_account_name" {
  description = "Name of the centralized (private-endpoint-only) storage account"
  value       = azurerm_storage_account.logs.name
}

output "platform_admins_group_id" {
  description = "Object ID of the platform-admins Entra ID group"
  value       = azuread_group.platform_admins.object_id
}

output "management_group_ids" {
  description = "IDs of the created management groups (empty if create_management_groups = false)"
  value = var.create_management_groups ? {
    root          = azurerm_management_group.root[0].id
    platform      = azurerm_management_group.platform[0].id
    landing_zones = azurerm_management_group.landing_zones[0].id
  } : {}
}
