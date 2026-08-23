# Network-Restricted Storage Account

**AZ-104 topics:** [Storage](../../notes/03-storage.md): storage firewalls, SAS tokens, replication, blob lifecycle management, versioning and soft delete.

Deploys a Storage Account that's locked down by default (`default_action = Deny`) and only reachable from a trusted VNet subnet (via service endpoint) or an explicitly allow-listed IP, plus a blob lifecycle policy, versioning, and a demo SAS token.

## What gets created?

- **Resource Group**
- **Virtual Network + Subnet** with a `Microsoft.Storage` service endpoint
- **Storage Account** (StorageV2, TLS 1.2 minimum, HTTPS-only, public blob access disabled)
  - Firewall: deny-by-default, trusted subnet + optional IP allow-list
  - Blob versioning + 14-day soft delete for blobs and containers
- **Two containers**: `logs` (subject to lifecycle rules) and `archive`
- **Blob lifecycle management policy** on `logs/`: Hot → Cool at 30 days, Cool → Archive at 90 days, delete at 365 days
- **Read-only account SAS** (output, marked sensitive) as a demo of SAS token generation

## Prerequisites

1. Azure CLI installed and logged in
2. Terraform 1.9+

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars: set subscription_id, and optionally your own IP + SAS window

terraform init
terraform plan
terraform apply
```

To see the SAS value: `terraform output -raw readonly_sas_query_string`

## Notes

- The account-level SAS here is generated from the storage account key for demo purposes. In a real application, prefer a **User Delegation SAS** (backed by Entra ID, short-lived, no shared key needed): generate it with `az storage blob generate-sas --auth-mode login`, not in Terraform.
- If you didn't add your workstation IP to `allowed_ip_addresses`, you won't be able to reach the storage account's data plane from outside Azure, only from `snet-trusted`. That's the point: try it, see it fail, then add your IP and see it succeed.
- For a version of this pattern using a **private endpoint** instead of a service endpoint, see the [`landing-zone`](../landing-zone/) example.

⚠️ **Don't forget** to run `terraform destroy` when you're done.
