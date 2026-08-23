variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
}

variable "name_prefix" {
  description = "Prefix used for naming resources (lowercase, no spaces)"
  type        = string
  default     = "az104-storage"
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "West Europe"
}

variable "replication_type" {
  description = "Storage replication type (LRS, ZRS, GRS, RAGRS, GZRS, RAGZRS)"
  type        = string
  default     = "LRS"
}

variable "allowed_ip_addresses" {
  description = "Public IP addresses (CIDR or single IP) allowed through the storage firewall, e.g. your own workstation IP for testing"
  type        = list(string)
  default     = []
}

variable "sas_start" {
  description = "Start timestamp (RFC3339) for the generated read-only SAS token"
  type        = string
}

variable "sas_expiry" {
  description = "Expiry timestamp (RFC3339) for the generated read-only SAS token"
  type        = string
}

variable "tags" {
  description = "Tags applied to all resources"
  type        = map(string)
  default = {
    Environment = "playground"
    Project     = "AZ-104-Storage"
  }
}
