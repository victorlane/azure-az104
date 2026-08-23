# AZ-104 Terraform Examples

Hands-on Terraform examples for practicing the concepts in the [study notes](../notes/). Each example is self-contained: its own state, its own `terraform.tfvars.example`, its own README, so you can `apply` one without pulling in the others.

None of this is AZ-104 exam content itself (the exam tests the Portal/CLI/PowerShell, not Terraform). It's a fast, repeatable way to stand up a realistic environment, then go poke at it in the Portal to build the muscle memory the exam actually wants.

## Examples

| Example | AZ-104 domain(s) | What it shows |
|---|---|---|
| [`vm-vnets`](vm-vnets/) | Compute, Networking | Two VMs, each in its own VNet: a sandbox for peering/NSG experiments |
| [`storage-account`](storage-account/) | Storage | Network-restricted storage account, blob lifecycle management, SAS tokens |
| [`entra-id-rbac`](entra-id-rbac/) | Identity and Governance | Entra ID users/groups, custom vs. built-in Azure RBAC roles |
| [`governance-policy`](governance-policy/) | Identity and Governance | Azure Policy (custom + built-in), resource locks, management groups, budgets |
| [`load-balancer-vmss`](load-balancer-vmss/) | Networking, Compute | Standard Load Balancer + autoscaling VM Scale Set + NAT Gateway |
| [`hub-spoke-network`](hub-spoke-network/) | Networking | VNet peering, Azure Bastion, user-defined routes, private DNS zones |
| [`backup-monitor`](backup-monitor/) | Monitoring and Backup | Recovery Services vault + backup policy, Log Analytics, alert rules |
| [`landing-zone`](landing-zone/) | **All five domains** | The "grand" example: a scaled-down, proper Azure landing zone tying governance, identity, networking, security, storage, and monitoring together |

Start with the topic-specific examples if you're studying one domain at a time; go straight to `landing-zone` if you want to see how it all fits together (it's also the most expensive one to run; see its README's cost table).

## Conventions across all examples

- **Provider versions:** `azurerm ~> 5.1`, `azuread ~> 3.9` (where used). v5 of `azurerm` changed defaults meaningfully from earlier versions (see the [5.0 upgrade guide](https://github.com/hashicorp/terraform-provider-azurerm/blob/main/website/docs/guides/5.0-upgrade-guide.html.markdown)). Most notably, it no longer auto-registers ~60 resource providers on your subscription. Every example sets `resource_provider_registrations = "core"` explicitly to avoid `MissingSubscriptionRegistration` errors on a fresh subscription.
- **Standard SKU only.** Basic SKU Public IPs and Load Balancers were fully retired on September 30, 2025. Every example uses Standard SKU, which is secure-by-default (you must explicitly allow traffic via NSG).
- **Ubuntu 24.04 LTS** is the default demo VM image where a Linux VM is needed.
- **Authentication:** all examples authenticate via your Azure CLI session (`az login`) rather than embedding credentials. No example needs a service principal secret in `.tfvars`.
- **`terraform.tfvars.example`** in each folder shows every variable you need to set; copy it to `terraform.tfvars` (already gitignored) and fill in real values. Never commit a populated `.tfvars`.

## Prerequisites (all examples)

- [Terraform](https://developer.hashicorp.com/terraform/downloads) 1.9+
- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli), logged in via `az login`
- An Azure subscription you're allowed to spend money in and delete resources from: **use a sandbox/dev subscription, not production**

## After you're done

```bash
terraform destroy
```

Every example's README repeats this, because Azure resources cost money whether or not you're using them, and it's the easiest step to forget after a study session.
