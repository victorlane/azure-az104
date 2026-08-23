output "recovery_services_vault_name" {
  description = "Name of the Recovery Services vault"
  value       = azurerm_recovery_services_vault.this.name
}

output "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics workspace receiving vault diagnostics"
  value       = azurerm_log_analytics_workspace.this.id
}

output "protected_vm_id" {
  description = "Resource ID of the VM protected by the backup policy"
  value       = azurerm_linux_virtual_machine.this.id
}

output "action_group_id" {
  description = "Resource ID of the action group used by the CPU alert"
  value       = azurerm_monitor_action_group.this.id
}
