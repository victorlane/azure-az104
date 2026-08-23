output "load_balancer_public_ip" {
  description = "Public IP address to browse to (should round-robin across VMSS instances)"
  value       = azurerm_public_ip.lb.ip_address
}

output "vmss_id" {
  description = "Resource ID of the VM Scale Set"
  value       = azurerm_linux_virtual_machine_scale_set.this.id
}

output "nat_gateway_public_ip" {
  description = "Public IP used for outbound traffic from the VMSS instances"
  value       = azurerm_public_ip.nat.ip_address
}
