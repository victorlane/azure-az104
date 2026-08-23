variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
}

variable "name_prefix" {
  description = "Prefix used for naming resources (lowercase, no spaces)"
  type        = string
  default     = "az104-bkup"
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "West Europe"
}

variable "vm_size" {
  description = "VM size for the demo VM being backed up"
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  description = "Admin username for the demo VM"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "SSH public key for the demo VM"
  type        = string
}

variable "backup_storage_redundancy" {
  description = "Recovery Services vault storage redundancy: LocallyRedundant, ZoneRedundant, or GeoRedundant"
  type        = string
  default     = "LocallyRedundant"
}

variable "backup_timezone" {
  description = "Timezone used for the backup schedule (Windows timezone ID)"
  type        = string
  default     = "W. Europe Standard Time"
}

variable "alert_email" {
  description = "Email address to receive Azure Monitor alerts"
  type        = string
}

variable "tags" {
  description = "Tags applied to all resources"
  type        = map(string)
  default = {
    Environment = "playground"
    Project     = "AZ-104-Backup-Monitor"
  }
}
