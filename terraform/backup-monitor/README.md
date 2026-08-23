# Backup & Monitoring

**AZ-104 topics:** [Monitoring and Backup](../../notes/06-monitoring-and-backup.md): Recovery Services vault, backup policy, Log Analytics, diagnostic settings, alert rules and action groups. This is the exam domain that was missing from the original notes entirely.

Deploys a demo VM protected by a daily backup policy in a Recovery Services vault, a Log Analytics workspace collecting the vault's own diagnostic logs, and a metric alert (with an action group) on the VM's CPU.

## What gets created?

- **Resource Group**, **VNet**, **Subnet**
- **Demo Linux VM** (Ubuntu 24.04), this is what gets backed up and monitored
- **Log Analytics Workspace** (30-day retention)
- **Action Group**, sends alert emails
- **Metric alert**: fires when the VM's average CPU exceeds 80% for 5 minutes
- **Recovery Services Vault** with a **daily backup policy** (23:00, 7-day retention)
- **Protected VM registration**, linking the demo VM to the vault + policy
- **Diagnostic setting** on the vault, sending backup job/report logs to the Log Analytics workspace

## Prerequisites

1. Azure CLI installed and logged in
2. Terraform 1.9+
3. SSH key pair for the demo VM

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars: set subscription_id, ssh_public_key, alert_email

terraform init
terraform plan
terraform apply
```

## Notes

- The **first backup** doesn't run immediately after `terraform apply`, it waits for the next scheduled window (or trigger one on-demand from the Portal: vault > Backup Items > your VM > Backup Now).
- Query backup health with KQL once logs start flowing, e.g.:
  ```kusto
  AddonAzureBackupJobs
  | where JobOperation == "Backup"
  | project TimeGenerated, BackupItemUniqueId, JobStatus, JobFailureCode
  ```
- This example uses a **metric alert** for CPU as a stand-in for the general "alert rules + action groups" mechanism. Azure Backup's own built-in email notifications (vault > Monitoring > Backup Alerts / Notifications) plus **Backup Reports** (also Log Analytics-backed) are the dedicated way to alert specifically on backup job failures. Configure those in the Portal, since they aren't fully exposed as their own Terraform resources.
- `storage_mode_type` on the vault can be upgraded (e.g. Locally → Geo redundant) later, but not downgraded, same rule as storage account replication.

⚠️ **Don't forget** to run `terraform destroy` when you're done. Note: a vault with backup data still associated will refuse to delete until you stop protection and remove the recovery points first. Terraform will surface this as a destroy error if you apply, let a backup actually run, and then try to destroy it the same day.
