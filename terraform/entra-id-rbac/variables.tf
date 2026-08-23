variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
}

variable "tenant_domain" {
  description = "Your Entra ID tenant's default domain, e.g. contoso.onmicrosoft.com"
  type        = string
}

variable "name_prefix" {
  description = "Prefix used for naming resources (lowercase, no spaces)"
  type        = string
  default     = "az104-identity"
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "West Europe"
}

variable "user_display_names" {
  description = "Display names for the demo users to create"
  type        = list(string)
  default     = ["Alice Admin", "Bob Reader"]
}

variable "tags" {
  description = "Tags applied to all resources"
  type        = map(string)
  default = {
    Environment = "playground"
    Project     = "AZ-104-Identity"
  }
}
