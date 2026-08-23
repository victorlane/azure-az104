# Governance: Policy, Locks, Tags, Management Groups & Budgets

**AZ-104 topics:** [Identity and Governance](../../notes/02-identity-and-governance.md): the "Manage Azure subscriptions and governance" half of domain 1, covering Azure Policy, resource locks, tags, management groups, and cost management.

Deploys one locked-down, policy-governed demo resource group, plus an optional management group hierarchy and a subscription-level budget with cost alerts.

## What gets created?

- **Resource Group** (`rg-*-demo`)
- **Resource lock**: `CanNotDelete` on the demo resource group
- **Custom Azure Policy definition**: denies creating taggable resources without a `CostCenter` tag, assigned to the demo resource group
- **Built-in Azure Policy assignment**: "Allowed locations", restricting the demo resource group to `allowed_locations`
- **Subscription budget** (`azurerm_consumption_budget_subscription`) with email alerts at 80% and 100% of the monthly amount
- *(optional, off by default)* **Management group hierarchy**: a root group with one `landing-zones` child

## Prerequisites

1. Azure CLI installed and logged in
2. Terraform 1.9+
3. **Resource Policy Contributor** (or Owner) on the subscription, for the policy definitions/assignments
4. **Cost Management Contributor** (or Owner) on the subscription, for the budget
5. *(only if `create_management_groups = true`)*: elevated access to manage management groups at tenant root scope, a Global Administrator grants this to themselves once via **Entra ID > Properties > Access management groups for Azure resources**, or `az rest --method POST --url "/providers/Microsoft.Authorization/elevateAccess?api-version=2016-07-01"`

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars: set subscription_id, budget_start_date (1st of a month), budget_alert_emails

terraform init
terraform plan
terraform apply
```

## Notes

- The `CostCenter` tag policy is scoped to the demo resource group only, not the whole subscription, so it won't interfere with anything else you have running. Try creating an untagged resource inside `rg-*-demo` afterwards and watch it get denied.
- **Azure Blueprints** used to be the standard way to package "policy + RBAC + templates" as one reusable artifact, but it's being retired (phased retirement from July 31, 2026, full retirement January 31, 2027). This example (and the [`landing-zone`](../landing-zone/) example) shows the modern replacement: plain Terraform + Azure Policy, no Blueprints dependency.
- `time_period.start_date` for a subscription budget must be the first of a month, at midnight UTC, and cannot be in the past relative to when you apply.

⚠️ **Don't forget** to run `terraform destroy` when you're done. You'll need to remove the `CanNotDelete` lock before `terraform destroy` can remove the resource group, Terraform handles that ordering automatically as long as you let it manage the lock (i.e., don't delete the lock resource out-of-band first).
