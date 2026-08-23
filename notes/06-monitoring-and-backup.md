[← Back to home](../README.md)

# Monitoring and Backup

Exam domain 5: **Monitor and maintain Azure resources** (10-15%). This domain wasn't covered in the original notes at all; it's new for this 2026 update.

## Azure Monitor

- The umbrella platform for metrics, logs, alerts, and visualizations across Azure.
- **Metrics:** lightweight, numeric, near-real-time time-series data (e.g., CPU %, network in/out). Stored for 93 days by default. Browse via **Metrics Explorer**.
- **Logs:** structured/unstructured event data, stored in a **Log Analytics workspace**, queried with **KQL** (Kusto Query Language).
- **Log settings / Diagnostic settings:** per-resource configuration that routes logs and metrics to a destination, Log Analytics workspace, Storage Account (for archival), or Event Hub (for streaming to external tools). A resource with no diagnostic setting configured emits no logs anywhere except the platform Activity Log.
- **Log Analytics queries (KQL) example:**
  ```kusto
  AzureActivity
  | where ActivityStatusValue == "Failure"
  | summarize count() by ResourceGroup, bin(TimeGenerated, 1h)
  ```
- **Alert rules:**
  - **Signal:** metric, log (query result), or activity log event that triggers evaluation
  - **Condition:** the threshold/logic applied to the signal
  - **Action Group:** what happens when the alert fires, email, SMS, push, webhook, Azure Function, Logic App, ITSM connector, or auto-scale action
  - **Alert processing rules:** apply broadly across many alerts, e.g. suppress notifications during a maintenance window, without touching each alert rule individually
- **Azure Monitor Insights** (VM insights, Storage insights, Network insights): pre-built dashboards and dependency maps for specific resource types, built on top of the same underlying metrics/logs. No separate data collection is needed beyond enabling the insight.

## Network Watcher (monitoring angle)

See also [Virtual Networking](05-virtual-networking.md#network-watcher).

- **Connection Monitor:** continuous, proactive network connectivity checks between a source (VM, on-prem agent) and a destination (VM, FQDN, URL, IP), alerts on latency/loss thresholds, unlike the one-shot "Connection troubleshoot" tool.
- **NSG flow logs / VNet flow logs:** record allow/deny decisions per flow, feed Traffic Analytics for visualization.

## Backup and Recovery

### Recovery Services Vault

- Storage entity that holds backup data and recovery points for VMs, SQL/SAP HANA in Azure VMs, and Azure Files.
- Also used as the target for **Azure Site Recovery** replication.
- Backup redundancy: LRS, ZRS, or GRS (cross-region restore available with GRS).
- Soft delete is on by default for the vault, a deleted backup item is retained (currently 14 days) before permanent removal, protecting against accidental or malicious deletion.

### Azure Backup vault

- The newer, lighter-weight vault type (distinct from Recovery Services vault) used for **Azure Backup for PaaS workloads**, Azure Database for PostgreSQL, Blob Storage (operational backup), and Disk backup.
- Know the distinction on the exam: **Recovery Services vault** = IaaS VMs/SQL/SAP/Files/Site Recovery; **Backup vault** = the newer PaaS-oriented workloads.

### Backup Policies

- Define **schedule** (how often a backup runs) and **retention** (how long each recovery point is kept, daily/weekly/monthly/yearly tiers).
- Applied to one or more protected items (e.g., several VMs share one policy).
- **Instant Restore** snapshots are kept locally for a short window (1-7 days) for fast recovery before data is transferred to the vault.

### Backup and Restore Operations

- On-demand backup vs. scheduled backup (per policy).
- Restore options for a VM: create a new VM, restore disk(s) only, or replace existing disks.
- File-level recovery is possible without restoring the whole VM (mounts recovery point as a drive via a Microsoft-provided script).

### Azure Site Recovery (ASR)

- Replicates VMs (Azure-to-Azure, on-prem-to-Azure, or VMware/Hyper-V-to-Azure) to a secondary region for disaster recovery.
- **RPO** (Recovery Point Objective) depends on replication frequency; **RTO** (Recovery Time Objective) depends on failover automation (recovery plans).
- **Failover** to the secondary region can be a test failover (isolated, non-disruptive) or a full/planned/unplanned failover.
- After the primary region recovers, **failback** replicates changes back and re-establishes the original direction.
- **Recovery plans** group VMs, define boot order, and can run scripts/Azure Automation runbooks between phases (e.g., bring up the database tier before the web tier).

### Reports and Alerts for Backup

- Built-in email notifications for backup failures, and configurable alerts via Azure Monitor on the vault's own metrics (e.g., backup health, jobs).
- **Backup Reports** (via a linked Log Analytics workspace) give longer-term trend data across all vaults in a subscription/tenant: useful for compliance auditing of backup coverage.

See the [`backup-monitor`](../terraform/backup-monitor/) Terraform example for a Recovery Services vault + backup policy + Log Analytics workspace + alert, wired together.

## Simulator-relevant details

- Configure diagnostic settings on a resource to send logs to a Log Analytics workspace.
- Create an alert rule with an action group that sends an email.
- Configure backup for an Azure VM and perform a restore.
