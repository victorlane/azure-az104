output "storage_account_name" {
  description = "Name of the storage account"
  value       = azurerm_storage_account.this.name
}

output "primary_blob_endpoint" {
  description = "Primary Blob service endpoint"
  value       = azurerm_storage_account.this.primary_blob_endpoint
}

output "trusted_subnet_id" {
  description = "Subnet ID allowed through the storage firewall via service endpoint"
  value       = azurerm_subnet.trusted.id
}

output "logs_container_url" {
  description = "URL of the 'logs' container (subject to the lifecycle policy)"
  value       = "${azurerm_storage_account.this.primary_blob_endpoint}${azurerm_storage_container.logs.name}"
}

output "readonly_sas_query_string" {
  description = "Account-level read-only SAS query string (demo only, prefer User Delegation SAS in production)"
  value       = data.azurerm_storage_account_sas.readonly.sas
  sensitive   = true
}
