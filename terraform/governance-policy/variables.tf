variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
}

variable "name_prefix" {
  description = "Prefix used for naming resources (lowercase, no spaces)"
  type        = string
  default     = "az104-gov"
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "West Europe"
}

variable "allowed_locations" {
  description = "Regions allowed by the 'Allowed locations' policy assignment"
  type        = list(string)
  default     = ["westeurope", "northeurope"]
}

variable "create_management_groups" {
  description = "Whether to create a small management group hierarchy. Requires elevated access (Global Admin -> User Access Administrator at tenant root scope), leave false if you don't have that."
  type        = bool
  default     = false
}

variable "monthly_budget_amount" {
  description = "Monthly budget amount in the subscription's billing currency"
  type        = number
  default     = 100
}

variable "budget_start_date" {
  description = "Start date (RFC3339, first of a month, UTC midnight) for the budget's time period"
  type        = string
}

variable "budget_alert_emails" {
  description = "Email addresses to notify when the budget threshold is hit"
  type        = list(string)
}

variable "tags" {
  description = "Tags applied to the demo resource group itself (note: the CostCenter policy only applies to resources *inside* it)"
  type        = map(string)
  default = {
    Environment = "playground"
    Project     = "AZ-104-Governance"
    CostCenter  = "training"
  }
}
