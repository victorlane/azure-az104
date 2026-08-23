variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
}

variable "name_prefix" {
  description = "Prefix used for naming resources (lowercase, no spaces)"
  type        = string
  default     = "az104-net"
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "West Europe"
}

variable "enable_bastion" {
  description = "Whether to deploy Azure Bastion in the hub (~$140/month even idle on the Basic SKU), set false to skip it and just look at the networking topology"
  type        = bool
  default     = true
}

variable "blocked_address_prefix" {
  description = "CIDR to demonstrate blocking via a user-defined route (next hop type 'None') on the spoke1 subnet"
  type        = string
  default     = "192.168.0.0/16"
}

variable "tags" {
  description = "Tags applied to all resources"
  type        = map(string)
  default = {
    Environment = "playground"
    Project     = "AZ-104-Networking"
  }
}
