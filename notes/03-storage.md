[← Back to home](../README.md)

# Storage

Exam domain 2: **Implement and manage storage** (15-20%).

## Storage Accounts

### Naming and Restrictions

- **Name:** 3-24 characters, lowercase letters and digits only, globally unique
- **Region-specific:** storage accounts are deployed to a specific region
- **Capacity:** up to 5 petabyte per storage account by default in most regions (limit varies per region/account, and can be raised via support request)
- **Endpoint format:** `https://<accountname>.<service>.core.windows.net/`

| Service                    | Endpoint pattern                           |
| --------------------------- | ------------------------------------------ |
| **Blob Storage**            | `https://<account>.blob.core.windows.net`  |
| **File Storage (SMB/NFS)**  | `https://<account>.file.core.windows.net`  |
| **Queue Storage**           | `https://<account>.queue.core.windows.net` |
| **Table Storage**           | `https://<account>.table.core.windows.net` |

### Storage Account Properties

- **Performance tiers:**
  - **Standard:** HDD-backed, lower cost, higher latency
  - **Premium:** SSD-backed, higher cost, lower latency, higher IOPS
- **Access tiers:** Hot, Cool, Cold, Archive (blob storage only)
- **Secure transfer:** HTTPS required for all API calls when enabled (default in new accounts)
- **Minimum TLS version:** TLS 1.2 is now the enforced minimum, TLS 1.0/1.1 can no longer be selected on new deployments.

### Storage Account Types

- **Standard General Purpose v2**, Hot, Cool, Cold, Archive tiers
- **Premium Block Blobs**
- **Premium File Shares**
- **Premium Page Blobs**

## Storage Services

Storage accounts contain several services:

- **Blob Containers** (Blob and Block storage)
- **Tables**
- **Queues**
- **Files**

## Replication Strategies

Redundancy options (you can upgrade to 'better' redundancy, but not downgrade):

### LRS (Locally Redundant Storage)

- Three replicas in 1 region
- Protects against disk, node, and rack failures
- Write is acknowledged once all replicas are committed

### ZRS (Zone Redundant Storage)

- Three replicas, three zones, 1 region
- Protects against disk, node, and zone failures
- Synchronous write to all zones

### GRS (Geo Redundant Storage)

- Works with region pairs
- No automated failover
- Six replicas, two regions (three per region)
- The three replicas per region can be in the same zone
- Protects against major regional incidents/disasters
- Asynchronous copy to the secondary region

### RA-GRS (Read-Access Geo Redundant Storage)

- GRS + read access to the secondary
- Separate secondary endpoint (which becomes the write endpoint during failover)
- Automated failover
- RPO delay until the secondary can be queried

### GZRS (Geo Zone Redundant Storage)

- Six replicas, 3+1 zones, two regions
- ZRS + geo redundancy

### RA-GZRS (Read-Access Geo Zone Redundant Storage)

- GZRS + read access on the secondary

## Secure Storage

### Storage Endpoints

- Firewalls and Virtual Networks restrict access to the storage account to specific subnets, virtual networks, and IP addresses
- Subnets and virtual networks must be in the same region or region pair as the storage account for service endpoints

See the [`storage-account`](../terraform/storage-account/) Terraform example for a hands-on network-restricted storage account.

## Blob Tiers and Lifecycle

### Blob Access Tiers

You can easily move to 'cooler' storage. Access costs are higher on colder storage:

- **Hot**, frequent access
- **Cool**, infrequent access
- **Cold**, rarely accessed
- **Archive**, long-term archival (offline, hours of rehydration time)

### Blob Lifecycle Management

- Delete blobs after their lifecycle
- Move blobs to other tiers
- Apply rules to specific paths/folders in the container ("filtered paths")

### Blob Object Replication

- Replicate at the container (folder) level instead of your entire storage account

## Security

### Storage Service Encryption

- **Microsoft-managed keys**
- **Customer-managed keys (CMK)**
- Automatic encryption/decryption of data
- Encrypted with AES256
- Always enabled

### Authentication and Access

- **Entra ID integration:** RBAC for fine-grained access control (preferred over storage keys)
- **Storage account keys:** full access to all services and data
- **Client-side encryption, HTTPS, and SMB 3.0** for data in transit
- **Private endpoints** for secure network access via a Virtual Network

### Shared Access Signatures (SAS)

SAS provides delegated access to storage resources without sharing account keys.

**SAS Types:**

- **Account SAS:** access to one or more storage services (blob, queue, table, file)
- **Service SAS:** access to specific resources within one service
- **User Delegation SAS:** secured with Entra ID credentials (blob storage only)

**SAS Components:**

- **Resource URI:** which resource is being made accessible
- **Permissions:** read, write, delete, list, add, create, update, process
- **Expiry time:** when the SAS expires (required)
- **IP restrictions:** limit access to specific IP ranges
- **Protocol:** HTTP/HTTPS enforcement

**SAS Revocation:**

- **Account key rotation:** renew the storage account key to invalidate all key-based SAS tokens
- [**Stored access policy:**](https://learn.microsoft.com/en-us/rest/api/storageservices/define-stored-access-policy) for service SAS, use policies for easier revocation
- **Short expiry times:** set short expiry times for better security

**SAS URL format:**

```
https://myaccount.blob.core.windows.net/mycontainer/myblob.txt?sv=2020-08-04&ss=bfqt&srt=sco&sp=rwdlacupx&se=2021-01-01T00:00:00Z&st=2020-01-01T00:00:00Z&spr=https&sig=signature
```

### Customer Managed Keys (CMK)

- Azure Key Vault for storing secrets/keys
- Azure Key Vault APIs to generate keys

### Security Best Practices

**Authentication & Authorization:**

- Use Entra ID authentication wherever possible instead of storage keys
- Implement least-privilege with RBAC
- Rotate storage account keys regularly
- Use User Delegation SAS for Entra ID integration

**Network Security:**

- Implement firewall rules and virtual network restrictions
- Use private endpoints for production workloads
- Enforce HTTPS-only traffic (secure transfer on)
- Implement IP allow-listing where possible

**Data Protection:**

- Enable soft delete for blobs and containers
- Use versioning for critical data
- Implement lifecycle management policies
- Regular backups to other regions

**Monitoring & Compliance:**

- Implement compliance policies with Azure Policy

### Import/Export Service

Physical import and export for data moving between on-premises and the cloud.

## Azure Files

### Characteristics and Protocols

- **SMB protocol**: versions 2.1, 3.0, and _3.1.1_ ([Windows Server 2022 and Windows 11 or later only](https://learn.microsoft.com/en-us/azure/storage/files/files-smb-protocol?tabs=azure-portal), see "Security" section)
- **Performance tiers:** Standard (HDD) and Premium (SSD)

**Windows:**

- **Port 445** must be open for Azure Files SMB

### Authentication Options

- **Storage account key**, full access
- **Entra ID Domain Services**, for [domain-joined](https://learn.microsoft.com/en-us/azure/virtual-desktop/azure-ad-joined-session-hosts) machines
- **Entra ID Kerberos**, for hybrid identity scenarios
- **On-premises AD DS** via Microsoft Entra Connect

### Azure File Sync

- **Lift and shift:** sync from on-prem to cloud for a hybrid setup
- Branch office backups
- Backup and disaster recovery
- File archiving
- Still HA-backed up to other Azure regions (three times)
- Soft delete policy (delete after `n` days)
- Versioning can be applied

### File Share Snapshots

- Snapshots stored in the cloud

### Azure Storage Explorer

- **Standalone app** (multiple storage accounts + subscriptions at once) or via Azure Portal
- Access to multiple accounts and subscriptions
- Create, delete, view, edit storage resources
- View and modify blob, queue, table, file, Cosmos DB storage, and Data Lake Storage
