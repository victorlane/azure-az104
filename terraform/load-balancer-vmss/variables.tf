variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
}

variable "name_prefix" {
  description = "Prefix used for naming resources (lowercase, no spaces)"
  type        = string
  default     = "az104-lb"
}

variable "location" {
  description = "Azure region (must support availability zones for the zones variable to be meaningful)"
  type        = string
  default     = "West Europe"
}

variable "zones" {
  description = "Availability zones to spread the public IPs, NAT Gateway, and VMSS across"
  type        = list(string)
  default     = ["1", "2", "3"]
}

variable "vm_size" {
  description = "VM size for the scale set instances"
  type        = string
  default     = "Standard_B1s"
}

variable "instance_count" {
  description = "Initial number of VMSS instances"
  type        = number
  default     = 2
}

variable "autoscale_min" {
  description = "Minimum VMSS instance count for autoscale"
  type        = number
  default     = 2
}

variable "autoscale_max" {
  description = "Maximum VMSS instance count for autoscale"
  type        = number
  default     = 5
}

variable "admin_username" {
  description = "Admin username for the VMSS instances"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "SSH public key for VMSS instance access"
  type        = string
}

variable "tags" {
  description = "Tags applied to all resources"
  type        = map(string)
  default = {
    Environment = "playground"
    Project     = "AZ-104-LoadBalancer"
  }
}
