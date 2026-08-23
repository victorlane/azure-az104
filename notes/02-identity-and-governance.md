[← Back to home](../README.md)

# Identity and Governance

Exam domain 1: **Manage Azure identities and governance** (20-25%).

## Entra ID Basics

- Has a flat structure: only users and groups (no **O**rganizational **U**nits or **G**roup **P**olicies)
- Supports federation
- Users can have multiple accounts
- An identity is a user or a service that can sign in (without metadata\*).
  - \*Think of, for example, a service account for accessing Azure Storage
- One tenant can have multiple subscriptions.
- Users can sign in as guests to another tenant.¹

¹ If company _Alpha_ has not configured [tenant restrictions](https://learn.microsoft.com/en-us/entra/external-id/tenant-restrictions-v2) in Entra ID, Jan@alpha.com can sign in to Contoso's tenant with his company account.

## Roles and Administration

- Global Administrators and User Administrators can create users.
- Entra ID roles (e.g., Global Admin, User Admin) are separate from Azure RBAC roles.
- Bulk-creating users is done via CSV upload (by global or user administrators).
- Best practice: have at least two dedicated Global Administrator accounts.
  - Microsoft's guidance: limit the number of Global Administrators, and keep **two dedicated cloud-only emergency access ("break-glass") accounts** that are not assigned to individuals, excluded from Conditional Access and MFA registration requirements, and monitored closely.
- **Self-Service Password Reset (SSPR)** lets users reset their own password without a helpdesk call. It requires registering authentication methods (phone, email, authenticator app).

## Groups

- Two types:
  - Security groups: used for assigning permissions.
  - Microsoft 365 groups: Teams, SharePoint, etc.
- Membership types:
  - Assigned: manually add to a group
  - Dynamic User: add a user to a group based on attributes
  - Dynamic Device: membership based on device attributes (e.g., "is this a corporate device?").

## Licenses

- P1 and P2 licenses can be assigned per user, similar to Microsoft 365.
- Know the features and differences between Free, P1, and P2 (Conditional Access and PIM require P1/P2; Identity Protection requires P2).

## Managing Access to Azure Resources (RBAC)

- **Owner**: full access, including delegating permissions
- **Contributor**: full access except managing permissions
- **Reader**: read-only access
- **User Access Administrator**: can manage role assignments
- Roles can be assigned at Management Group, Subscription, Resource Group, or individual Resource scope. Access is inherited downward.
- Use `az role assignment list --all` or the Portal's **Access control (IAM) > View my access** to interpret effective/inherited assignments.

## Region Pairs

- Always at least 300 miles apart.
- Prioritized for failover and recovery during a disaster.
- Use rolling updates to minimize downtime.

## Availability and Structure

- Availability zones are physically separate datacenters within a single region.
- Resource groups are used as containers for resources (VMs, storage accounts, databases, etc.).
  - Can contain resources from different regions.
  - Resources can be moved between groups and can communicate with each other.

## Management Hierarchy

Management Group > Subscription > Resource Group > Resource

- Management groups organize subscriptions for governance and RBAC.
- Supports up to six nested levels (not counting the root and subscription level).

## Resource Locking

- Protects against unexpected deletes or changes.
- Can be applied at the subscription, resource group, or resource level.
- Lock types:
  - **CanNotDelete**: read/update allowed, delete not.
  - **ReadOnly**: read-only, **_no updates or deletes_**
    - No VM restarts or shutdowns

## Tags

- 50 tags per resource limit
- Useful for organization, automation, and cost management (FinOps)

## Azure Policy

- Defines and enforces standards and compliance rules across Azure resources.
- **Policy Initiative**: a bundle of policy definitions (e.g., ISO-27001).
- Effects include `Deny`, `Audit`, `AuditIfNotExists`, `DeployIfNotExists`, `Modify`, and `Disabled`.
- Assignable at Management Group, Subscription, or Resource Group scope, with optional exemptions/exclusions.
- See the [`governance-policy`](../terraform/governance-policy/) Terraform example for a hands-on custom policy + assignment + lock.

## Cost Management

- **Budgets**: set spend thresholds per scope with alert emails at configurable percentages.
- **Cost alerts**: notify on anomalies or forecast overruns.
- **Azure Advisor**: recommends cost, security, reliability, and performance improvements based on your actual usage.

## Blueprints (being retired)

- Azure Blueprints (Preview) is being retired, with a phased retirement starting **July 31, 2026** and full retirement on **January 31, 2027**. Don't build new environments on it.
- Microsoft's replacement is **Azure Deployment Stacks** (manages the lifecycle/locking of a deployed set of resources) + **Template Specs** (stores/versions the templates), combined with **Management Groups + Azure Policy (initiatives)**.
- This repo's `landing-zone` Terraform example achieves the same "repeatable, governed environment" goal directly with Terraform + Azure Policy, without depending on Blueprints.
