# VNet Playground

**AZ-104 topics:** [Virtual Networking](../../notes/05-virtual-networking.md) (VNets, subnets, NSGs, public IPs), [Compute](../../notes/04-compute-and-deployment.md) (Linux VMs).

This Terraform configuration deploys two VMs in regions of your choice (both West Europe by default), each in its own VNet. Use it to experiment with peerings, subnet layout, NSG rules, etc.

[Authenticate Terraform](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/guides/azure_cli) via the Azure CLI
(_set your `subscription_id` in `terraform.tfvars`_)

## What gets created?

### For each VM:

- **Resource Group**: separate resource groups for VM1 and VM2
- **Virtual Network**: its own VNet per VM with configurable CIDR blocks
- **Subnet**: subnet within each VNet for the VM
- **Network Security Group**: NSG with rules for SSH (22), RDP (3389), and HTTP (80)
- **Public IP**: Standard SKU static public IP for external access
- **Network Interface**: NIC connecting the VM to the subnet
- **Virtual Machine**: Ubuntu 24.04 LTS Linux VM

### Default configuration:

- **VM1**: in VNet `10.1.0.0/16`, subnet `10.1.1.0/24`
- **VM2**: in VNet `10.2.0.0/16`, subnet `10.2.1.0/24`
- **Both VMs**: Ubuntu 24.04 LTS, `Standard_B1s` size
- **Location**: West Europe (configurable)

## Prerequisites

1. **Azure CLI** installed and logged in
2. **Terraform** installed (version 1.9+)
3. **SSH key pair** for VM access

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars: set subscription_id and ssh_public_key

terraform init
terraform plan
terraform apply
```

⚠️ **Don't forget** to remove the resources after your experiments with `terraform destroy`!
