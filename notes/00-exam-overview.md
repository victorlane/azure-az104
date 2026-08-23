[← Back to home](../README.md)

# Exam Overview

AZ-104 is a multiple-choice exam. You get 100 minutes for the exam (more with accommodations, or a non-English language version). A score of 700+ (out of 1000) is required to pass. There's no free retake included when you book, but you can book a retake 24 hours after a failed attempt (a second fail means a 14-day wait).

> Skills measured according to Microsoft, version **April 17, 2026**. Microsoft updates this periodically; always check the [official study guide](https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/az-104) for the current breakdown.

## The 5 domains

| # | Domain | Weight | Notes |
|---|--------|--------|-------|
| 1 | Manage Azure identities and governance | 20-25% | [Identity and Governance](02-identity-and-governance.md) |
| 2 | Implement and manage storage | 15-20% | [Storage](03-storage.md) |
| 3 | Deploy and manage Azure compute resources | 20-25% | [Compute and Deployment](04-compute-and-deployment.md) |
| 4 | Implement and manage virtual networking | 15-20% | [Virtual Networking](05-virtual-networking.md) |
| 5 | Monitor and maintain Azure resources | 10-15% | [Monitoring and Backup](06-monitoring-and-backup.md) |

See also [Tools and Management](01-tools-and-management.md) (Portal/CLI/PowerShell/Cloud Shell). It isn't a separate exam domain, but it's relevant across all five domains.

## General knowledge to have upfront

- Entra ID (formerly Azure **A**ctive **D**irectory) is cloud-based identity and access management.
- Azure Resource Manager (ARM) is the engine that creates, deletes, and modifies resources.
  - Operations via Terraform, REST API, CLI, etc. are all handled by ARM under the hood.
- _Everything_ in Azure is logged by default (Activity Log).
- Know the differences between:
  - Entra ID roles vs Azure RBAC roles
  - Governance tools: Policy, Locks, Tags, Management Groups
- Azure stores your data/storage at least three times by default, within at least one region (see [replication strategies](03-storage.md#replication-strategies)).
- **Basic SKUs are dead:** Basic Public IP and Basic Load Balancer were fully retired on September 30, 2025. Anywhere you used to see "Basic", you now use **Standard** (see [Virtual Networking](05-virtual-networking.md)).

## Hands-on practice

Besides these notes: practice in a sandbox subscription yourself (or use the [Terraform examples](../terraform/README.md) in this repo). The simulator tasks on the exam test whether you can actually configure resources, not just whether you know the theory.

See [Simulator Tasks](07-simulator-tasks.md) for a list of known lab types.
