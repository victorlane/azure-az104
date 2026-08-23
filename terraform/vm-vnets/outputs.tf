output "vm1_public_ip" {
  description = "Public IP address of VM1"
  value       = azurerm_public_ip.vm1_public_ip.ip_address
}

output "vm2_public_ip" {
  description = "Public IP address of VM2"
  value       = azurerm_public_ip.vm2_public_ip.ip_address
}

output "vm1_private_ip" {
  description = "Private IP address of VM1"
  value       = azurerm_network_interface.vm1_nic.private_ip_address
}

output "vm2_private_ip" {
  description = "Private IP address of VM2"
  value       = azurerm_network_interface.vm2_nic.private_ip_address
}

output "vm1_ssh_connection_command" {
  description = "SSH command to connect to VM1"
  value       = "ssh ${var.admin_username}@${azurerm_public_ip.vm1_public_ip.ip_address}"
}

output "vm2_ssh_connection_command" {
  description = "SSH command to connect to VM2"
  value       = "ssh ${var.admin_username}@${azurerm_public_ip.vm2_public_ip.ip_address}"
}

output "vm1_resource_group" {
  description = "Resource group name for VM1"
  value       = azurerm_resource_group.vm1_rg.name
}

output "vm2_resource_group" {
  description = "Resource group name for VM2"
  value       = azurerm_resource_group.vm2_rg.name
}

output "vm1_vnet_id" {
  description = "VNet ID for VM1"
  value       = azurerm_virtual_network.vm1_vnet.id
}

output "vm2_vnet_id" {
  description = "VNet ID for VM2"
  value       = azurerm_virtual_network.vm2_vnet.id
}

output "vm1_subnet_id" {
  description = "Subnet ID for VM1"
  value       = azurerm_subnet.vm1_subnet.id
}

output "vm2_subnet_id" {
  description = "Subnet ID for VM2"
  value       = azurerm_subnet.vm2_subnet.id
}
