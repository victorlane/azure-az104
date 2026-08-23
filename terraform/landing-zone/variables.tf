variable "subscription_id" {
  description = "Azure Subscription ID this landing zone is deployed into"
  type        = string
}

variable "tenant_domain" {
  description = "Your Entra ID tenant's default domain, e.g. contoso.onmicrosoft.com"
  type        = string
}

variable "workload" {
  description = "Short workload/company name used in resource naming, lowercase, no spaces"
  type        = string
  default     = "az104lz"
}

variable "environment" {
  description = "Environment short name used in resource naming"
  type        = string
  default     = "prod"
}

variable "location" {
  description = "Azure region for all resources"
  type        = string
  default     = "West Europe"
}

variable "region_codes" {
  description = "Map of Azure region display names to short codes, used for resource naming"
  type        = map(string)
  default = {
    "West Europe"  = "weu"
    "North Europe" = "neu"
    "East US"      = "eus"
    "East US 2"    = "eus2"
  }
}

variable "hub_address_space" {
  description = "Address space for the hub VNet"
  type        = string
  default     = "10.100.0.0/16"
}

variable "spoke_address_space" {
  description = "Address space for the landing zone spoke VNet"
  type        = string
  default     = "10.101.0.0/16"
}

variable "enable_firewall" {
  description = "Deploy Azure Firewall in the hub to centrally route and inspect spoke traffic. This is the most expensive resource in this example (Standard SKU: roughly $1.25/hour plus data processing, i.e. ~$900+/month), leave false to review the plan/architecture without paying for it."
  type        = bool
  default     = false
}

variable "enable_bastion" {
  description = "Deploy Azure Bastion in the hub for browser-based VM access (Basic SKU, ~$140/month even idle)"
  type        = bool
  default     = true
}

variable "create_management_groups" {
  description = "Create a small management group hierarchy and move this subscription into it. Requires elevated access at tenant root scope; see README."
  type        = bool
  default     = false
}

variable "admin_group_members" {
  description = "Object IDs of existing Entra ID users to add as owners/members of the platform-admins group (in addition to the identity running Terraform)"
  type        = list(string)
  default     = []
}

variable "allowed_locations" {
  description = "Regions allowed by the 'Allowed locations' policy assignment"
  type        = list(string)
  default     = ["westeurope", "northeurope"]
}

variable "monthly_budget_amount" {
  description = "Monthly budget amount in the subscription's billing currency"
  type        = number
  default     = 250
}

variable "budget_start_date" {
  description = "Start date (RFC3339, first of a month, UTC midnight) for the budget's time period"
  type        = string
}

variable "budget_alert_emails" {
  description = "Email addresses to notify when the budget threshold is hit"
  type        = list(string)
}

variable "log_retention_days" {
  description = "Retention period in days for the central Log Analytics workspace"
  type        = number
  default     = 30
}

variable "tags" {
  description = "Extra tags merged onto every resource, on top of the standard Environment/Workload/ManagedBy tags"
  type        = map(string)
  default     = {}
}
