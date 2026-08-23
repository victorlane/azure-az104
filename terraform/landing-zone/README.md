# Landing Zone, a Proper Azure Account Setup

**AZ-104 topics:** all five domains at once: [Identity and Governance](../../notes/02-identity-and-governance.md), [Storage](../../notes/03-storage.md), [Compute and Deployment](../../notes/04-compute-and-deployment.md), [Virtual Networking](../../notes/05-virtual-networking.md), [Monitoring and Backup](../../notes/06-monitoring-and-backup.md).

This is the "how would you actually set up Azure" example. Every other Terraform example in this repo demonstrates one topic in isolation; this one shows how governance, identity, networking, security, and monitoring fit together into a single coherent environment, a scaled-down version of what Microsoft calls an [**Azure landing zone**](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/landing-zone/) in the Cloud Adoption Framework (CAF).

**Scope note:** a real enterprise landing zone spans *multiple subscriptions* (one per "platform" area: identity, management, connectivity; plus one per workload) managed by Microsoft's own [Azure landing zone Terraform module](https://github.com/Azure/terraform-azurerm-caf-enterprise-scale). This example condenses that pattern into a **single subscription** with two resource groups (`hub` and `spoke`) standing in for what would otherwise be separate subscriptions, so you can actually deploy and study it in a training/sandbox subscription. Some AZ-104 topics here (Azure Firewall, management groups) go slightly beyond what the exam tests directly. They're included because they're what a real landing zone needs, and the notes below call out where the exam's scope actually ends.

## What gets created?

**Governance**
- Custom policy definition + subscription assignment: deny resources without a `CostCenter` tag (hub/spoke resource groups excluded)
- Built-in policy assignment: "Allowed locations", restricted to `allowed_locations`
- `CanNotDelete` locks on both resource groups
- Subscription budget with 80%/100% email alerts
- *(optional)* a 3-level management group hierarchy (`root` → `platform` / `landing-zones`), with this subscription moved under `landing-zones`

**Identity**
- `platform-admins` Entra ID group
- Custom `landing-zone-operator` role (start/restart/read compute + network, no delete, no RBAC management), assigned to the group at both resource group scopes

**Networking (hub)**
- Hub VNet, `AzureFirewallSubnet`, `AzureBastionSubnet`
- *(optional, cost warning below)* Azure Firewall (Standard) + a firewall policy allowing outbound HTTPS/DNS from the spoke
- *(optional)* Azure Bastion (Basic)

**Networking (spoke)**
- Spoke VNet with a workload subnet and a dedicated private-endpoints subnet
- NSG allowing SSH/RDP only from the Bastion subnet
- Peering to the hub (both directions, `allow_forwarded_traffic = true` so the firewall path works when enabled)
- Route table: default route via the firewall when `enable_firewall = true`, otherwise straight to `Internet`

**Security**
- Central Key Vault: RBAC-authorized, purge protection on, **no public network access**, reachable only via its private endpoint
- A demo secret, plus role assignments (Key Vault Administrator for the deployer, Key Vault Secrets User for `platform-admins`)

**Storage**
- Central storage account for diagnostics/logs: TLS 1.2, versioning, soft delete, **no public network access**, reachable only via its private endpoint
- Private DNS zones for Blob and Key Vault, hosted in the hub, linked to both VNets. This is the full private-endpoint-plus-DNS pattern that the smaller [`hub-spoke-network`](../hub-spoke-network/) and [`storage-account`](../storage-account/) examples deliberately left out

**Monitoring**
- Central Log Analytics workspace
- Diagnostic settings routing Key Vault, storage, and (if enabled) Firewall logs there
- An action group wired to your alert emails

## Prerequisites

1. Azure CLI installed and logged in (`az login`), used by both the `azurerm` and `azuread` providers
2. Terraform 1.9+
3. **Owner** (or an equivalent combination of Contributor + User Access Administrator + Resource Policy Contributor) on the subscription
4. Enough Entra ID rights to create a group (e.g. **Groups Administrator**)
5. *(only if `create_management_groups = true`)*: elevated access at tenant root scope; see the [`governance-policy`](../governance-policy/) example's README for how to grant it

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars, at minimum: subscription_id, tenant_domain, budget_start_date, budget_alert_emails

terraform init
terraform plan
terraform apply
```

## Cost warnings

This example defaults to the cheapest configuration that still demonstrates every pattern:

| Resource | Default | Approx. cost if enabled |
|---|---|---|
| Azure Firewall (Standard) | **off** (`enable_firewall = false`) | ~$1.25/hour + data processing, roughly **$900+/month** if left running |
| Azure Bastion (Basic) | **on** | ~$140/month even idle |
| Private endpoints (x2), Key Vault, Log Analytics, storage account | on | low, usage-based |

Leave `enable_firewall = false` unless you specifically want to exercise the firewall-routed path. The plan/apply still shows you the whole architecture either way, since the route table and diagnostic settings adapt automatically based on the flag.

## Notes

- **Why not Azure Blueprints?** It's being retired (phased retirement from July 31, 2026, full retirement January 31, 2027). This example is the direct, supported replacement pattern: plain Terraform for repeatable deployment and Azure Policy for guardrails, with no Blueprints dependency. See [Identity and Governance](../../notes/02-identity-and-governance.md#blueprints-being-retired).
- **Why is Azure Firewall optional and off by default?** It isn't actually in the AZ-104 skills-measured list (it's more of an AZ-700/AZ-500 topic), it's included here because it's what Microsoft's own landing zone reference architecture uses for hub-spoke traffic inspection, and because the cost is real enough that it shouldn't be a surprise default in a study repo.
- **Why is `create_management_groups` off by default?** Most sandbox/training subscriptions don't grant elevated access to manage management groups out of the box, and the rest of this example works completely independently of whether management groups exist. The policy/budget/lock resources are assigned directly at the subscription, not at a management group.
- If you enable the firewall after first applying without it, `terraform apply` will change the spoke route table's next hop and add the firewall in the same run. No need to taint or recreate anything.

⚠️ **Don't forget** to run `terraform destroy` when you're done. Destroy order matters here: Terraform will remove the `CanNotDelete` locks before deleting the resource groups automatically, as long as you let Terraform manage the full lifecycle (don't delete the locks out-of-band first).
