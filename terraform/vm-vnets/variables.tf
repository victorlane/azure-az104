variable "location1" {
  description = "The Azure Region for VM1"
  type        = string
  default     = "West Europe"
}

variable "location2" {
  description = "The Azure Region for VM2"
  type        = string
  default     = "West Europe"
}

variable "vm1_name" {
  description = "Name for Virtual Machine 1"
  type        = string
  default     = "vm1"
}

variable "vm2_name" {
  description = "Name for Virtual Machine 2"
  type        = string
  default     = "vm2"
}

variable "vm_size" {
  description = "Size of the virtual machines"
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  description = "Admin username for the VMs"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "SSH public key for VM access"
  type        = string
}

variable "vm1_vnet_cidr" {
  description = "CIDR block for VM1 VNet"
  type        = string
  default     = "10.1.0.0/16"
}

variable "vm2_vnet_cidr" {
  description = "CIDR block for VM2 VNet"
  type        = string
  default     = "10.2.0.0/16"
}

variable "vm1_subnet_cidr" {
  description = "CIDR block for VM1 subnet"
  type        = string
  default     = "10.1.1.0/24"
}

variable "vm2_subnet_cidr" {
  description = "CIDR block for VM2 subnet"
  type        = string
  default     = "10.2.1.0/24"
}

variable "environment" {
  description = "Environment tag"
  type        = string
  default     = "playground"
}


variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
}
