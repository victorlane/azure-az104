output "hub_vnet_id" {
  description = "Resource ID of the hub VNet"
  value       = azurerm_virtual_network.hub.id
}

output "spoke1_vnet_id" {
  description = "Resource ID of spoke1's VNet"
  value       = azurerm_virtual_network.spoke1.id
}

output "spoke2_vnet_id" {
  description = "Resource ID of spoke2's VNet"
  value       = azurerm_virtual_network.spoke2.id
}

output "bastion_fqdn" {
  description = "DNS name of the Bastion host, if enabled"
  value       = var.enable_bastion ? azurerm_bastion_host.this[0].dns_name : null
}

output "private_dns_zone_id" {
  description = "Resource ID of the centrally hosted private DNS zone"
  value       = azurerm_private_dns_zone.blob.id
}
