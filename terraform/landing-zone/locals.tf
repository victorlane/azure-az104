# Centralized naming convention (loosely following the Cloud Adoption Framework's
# <resource-type>-<workload>-<environment>-<region>-<instance> pattern) and common
# tags, so every resource in this landing zone is named and tagged consistently
# instead of ad hoc per resource.

locals {
  region_code = var.region_codes[var.location]

  name = "${var.workload}-${var.environment}-${local.region_code}"

  common_tags = merge(var.tags, {
    Environment = var.environment
    Workload    = var.workload
    ManagedBy   = "terraform"
  })
}
