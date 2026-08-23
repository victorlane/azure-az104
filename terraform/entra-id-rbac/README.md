# Entra ID Users, Groups & RBAC

**AZ-104 topics:** [Identity and Governance](../../notes/02-identity-and-governance.md): Entra ID users/groups, built-in vs custom Azure RBAC roles, role assignment scope.

Creates a couple of demo Entra ID users and groups, then assigns them access to a resource group: one group via a **custom role definition** (start/restart/stop VMs only, no delete), the other via the **built-in Reader role**. This is the RBAC half of AZ-104 domain 1; the governance half (Policy, locks, tags, management groups) lives in the [`governance-policy`](../governance-policy/) example.

## What gets created?

- **Resource Group**, the scope for all role assignments
- **2 Entra ID users** (`azuread_user`) with a random initial password and forced password change on first login
- **2 Entra ID security groups** (`azuread_group`), both containing the demo users:
  - `*-cloud-admins` → assigned the custom `vm-operator` role
  - `*-readers` → assigned the built-in `Reader` role
- **1 custom role definition** (`azurerm_role_definition`) scoped to the resource group, granting only VM start/restart/deallocate + read
- **2 role assignments** linking the groups to their respective roles at resource-group scope

## Prerequisites

1. Azure CLI installed and logged in (`az login`), used by both the `azurerm` and `azuread` providers
2. Terraform 1.9+
3. Enough Entra ID permissions to create users/groups (e.g. **User Administrator** or **Groups Administrator**) and enough Azure RBAC permissions to create role definitions/assignments (e.g. **User Access Administrator** or **Owner**) on the target subscription

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars: set subscription_id and tenant_domain

terraform init
terraform plan
terraform apply
```

Retrieve the demo users' initial passwords with:

```bash
terraform output -json user_initial_passwords
```

## Notes

- **Self-Service Password Reset (SSPR)** is a tenant-wide policy configured in the Entra ID admin center / Microsoft Entra portal, not something the `azuread` provider exposes. There's no Terraform resource for it. Know this as a portal-only task for the exam.
- Interpreting *effective* access (inherited from Management Group/Subscription down to this Resource Group) is best done with `az role assignment list --all --scope <resource-group-id>` or the Portal's **Access control (IAM) > View my access**, not just by reading this one Terraform config.

⚠️ **Don't forget** to run `terraform destroy` when you're done. This also removes the demo users/groups from your tenant.
