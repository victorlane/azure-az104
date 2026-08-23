[← Back to home](../README.md)

# Compute and Deployment

Exam domain 3: **Deploy and manage Azure compute resources** (20-25%). This is the domain with the broadest scope: IaC templates, VMs, scale sets, containers, and App Service all live here.

## ARM Templates and Bicep

### Azure Resource Manager (ARM) Basics

- **ARM** is the deployment and management service for Azure
- All Azure operations (Portal, CLI, PowerShell, REST API) go through ARM
- Provides a consistent management layer for all resources
- Supports declarative infrastructure-as-code via templates

### ARM Templates

Infrastructure-as-code in JSON format for Azure resources.

#### Template Structure

Sections in ARM templates:

- **`$schema`**, version of the template language
- **`contentVersion`**, version of your template (for change tracking; Azure does nothing with it)
- **`parameters`**, input values during deployment
- **`variables`**, reusable values within the template
- **`functions`**, user-defined functions **_optional_**
- **`resources`**, the resources being deployed
- **`outputs`**, values returned after deployment

#### Template Export

- Via Portal: _Resource_ > Automation > Export Template
- Can be exported at the level of:
  - Resource Group (all resources)
  - Individual resources
  - Deployment history

#### Template Features

- **Automatic validation** during deployment
- **Dependency management:** ARM automatically detects dependencies
- **Modular:** use linked (to another file)/nested templates to reuse templates
- **Idempotent:** multiple deployments produce the same result (in [_incremental_ mode](https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/deployment-modes))
- **Rollbacks** on deployment failures
- [**What-if deployments**](https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/deploy-what-if?tabs=azure-powershell) to preview changes

#### Deployment Mode

- **Incremental mode** (default): adds resources, modifies existing resources
- **Complete mode:** deletes resources not present in the template (within the resource group)

### Bicep

Domain-specific language (DSL) for Azure resource deployment. Bicep is now Microsoft's recommended default over raw ARM JSON.

#### Bicep Advantages

- **Simpler syntax** than ARM JSON
- **Azure-only**, optimized specifically for Azure resources
- **Automatic dependency detection** between resources
- **Type safety** and IntelliSense support in VS Code
- **Transpiles to ARM JSON**, full ARM compatibility

#### Bicep vs ARM JSON

```bicep
// Bicep syntax
resource storageAccount 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: storageAccountName
  location: location
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
}
```

```json
{
  "$schema": "https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#",
  "contentVersion": "1.0.0.0",
  "resources": [
    {
      "type": "Microsoft.Storage/storageAccounts",
      "apiVersion": "2023-01-01",
      "name": "[parameters('storageAccountName')]",
      "location": "[parameters('location')]",
      "sku": {
        "name": "Standard_LRS"
      },
      "kind": "StorageV2",
      "properties": {}
    }
  ],
  "parameters": {
    "storageAccountName": {
      "type": "string"
    },
    "location": {
      "type": "string"
    }
  }
}
```

#### Template Libraries

- **Azure Quickstart Templates:** community-driven template library
- **Template Gallery** in the Azure Portal
- **Bicep** VS Code extension (linting, IntelliSense, decompile from ARM JSON)

Use Azure Key Vault for sensitive parameters (`getSecret()` reference in Bicep/ARM, never a plaintext parameter default).

## Virtual Machines

### Creating and Configuring VMs

- **Sizing:** choose a VM size series based on workload (general purpose `B`/`D`, compute-optimized `F`, memory-optimized `E`, storage-optimized `L`, GPU `N`). Resizing a running VM requires it to support the target size on the current hardware cluster, otherwise it must be deallocated first.
- **Encryption at host:** encrypts temp/OS/data disk data on the host itself (not just the disk), covering data that Azure Disk Encryption alone wouldn't reach, needs to be enabled per-subscription first via a feature registration.
- **Moving a VM:** you can move a VM to another resource group or subscription; moving to another **region** is not a simple move operation, it requires redeployment (e.g., via Azure Resource Mover or IaC) since a VM resource is region-bound.
- **Disks:** OS disk + optional data disks. Managed disks (Standard HDD, Standard SSD, Premium SSD, Ultra Disk, Premium SSD v2) remove the need to manage storage accounts for disks directly.
- **Availability options:**
  - **Availability Set:** groups VMs across Fault Domains (shared power/network) and Update Domains (patched together) within one datacenter. No SLA on its own without Premium/Ultra disks.
  - **Availability Zone:** spreads VMs across physically separate datacenters within a region, protects against a full datacenter outage.
- **VM Scale Sets (VMSS):** deploy and manage a set of identical, auto-scaling VMs behind a load balancer. See the [`load-balancer-vmss`](../terraform/load-balancer-vmss/) Terraform example.

## Containers

- **Azure Container Registry (ACR):** private registry for container images, supports geo-replication and Microsoft Entra-based access.
- **Azure Container Instances (ACI):** run a single container (or container group) without managing a VM or orchestrator, fast startup, billed per second.
- **Azure Container Apps:** managed serverless containers built on Kubernetes/KEDA/Dapr under the hood, with built-in autoscaling (including scale-to-zero), revisions, and traffic splitting. It's the modern default for "just run my container(s)" without managing AKS.
- Sizing/scaling: ACI scales per container group manually; Container Apps scales automatically based on HTTP traffic, CPU/memory, or custom KEDA scalers.

## Azure App Service

- **App Service plan:** defines the compute tier (Free/Shared/Basic/Standard/Premium/Isolated) and region shared by one or more web apps.
- **Scaling:**
  - Vertical (scale up): change the App Service plan tier/size.
  - Horizontal (scale out): increase instance count, manually or via autoscale rules.
- **Deployment slots:** staging environments (e.g., `staging`) with the same host, allowing **slot swap** for zero-downtime deployments and easy rollback. Available from Standard tier and up.
- **Custom domains & TLS:** map a custom DNS name (CNAME/A record + domain verification TXT record), then bind a free managed certificate, an uploaded certificate, or a Key Vault-backed certificate.
- **Networking:** VNet integration (outbound to a VNet), private endpoints (inbound), access restrictions (IP/service-endpoint allow lists), and hybrid connections.
- **Backup:** built-in backup to a storage account (app content, configuration, and optionally a linked database), requires Standard tier or higher.

## Simulator-relevant details

- ARM template "what-if" and Bicep decompile are both fair game as portal tasks.
- Know where to click for: resize a VM, move a VM to another resource group, add a data disk, create a deployment slot, and configure autoscale on an App Service plan or VMSS.
