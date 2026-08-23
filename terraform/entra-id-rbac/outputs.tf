output "resource_group_name" {
  description = "Name of the resource group used as the RBAC scope"
  value       = azurerm_resource_group.this.name
}

output "cloud_admins_group_id" {
  description = "Object ID of the cloud-admins group (custom vm-operator role)"
  value       = azuread_group.cloud_admins.object_id
}

output "readers_group_id" {
  description = "Object ID of the readers group (built-in Reader role)"
  value       = azuread_group.readers.object_id
}

output "vm_operator_role_definition_id" {
  description = "Resource ID of the custom vm-operator role definition"
  value       = azurerm_role_definition.vm_operator.role_definition_resource_id
}

output "user_principal_names" {
  description = "UPNs of the created demo users"
  value       = [for u in azuread_user.this : u.user_principal_name]
}

output "user_initial_passwords" {
  description = "Initial (must-change-on-first-login) passwords for the demo users"
  value       = { for name, p in random_password.user : name => p.result }
  sensitive   = true
}
