# Hub-Spoke Network

**AZ-104 topics:** [Virtual Networking](../../notes/05-virtual-networking.md): VNet peering, NSGs, Azure Bastion, user-defined routes, private DNS zones. This is the domain-4 topic list almost bullet-for-bullet.

Builds a hub VNet with Azure Bastion and a centrally hosted private DNS zone, plus two spoke VNets peered to the hub, each with their own NSG and (on spoke1) a user-defined route.

## What gets created?

- **Hub**: resource group, VNet (`10.0.0.0/16`), `AzureBastionSubnet`, Azure Bastion (Basic SKU)
- **Spoke1**: resource group, VNet (`10.1.0.0/16`), workload subnet, NSG (SSH/RDP allowed only from the Bastion subnet), route table blocking a legacy CIDR
- **Spoke2**: resource group, VNet (`10.2.0.0/16`), workload subnet, NSG (same pattern)
- **4 peering links**: hub↔spoke1 and hub↔spoke2 (each direction is a separate resource)
- **Private DNS zone** (`privatelink.blob.core.windows.net`) hosted in the hub, linked to all three VNets

## Prerequisites

1. Azure CLI installed and logged in
2. Terraform 1.9+

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars: set subscription_id

terraform init
terraform plan
terraform apply
```

## Notes

- **Peering is not transitive.** Spoke1 cannot reach spoke2 through the hub with peering alone; each peering link only connects the two VNets it's directly between. Making spoke-to-spoke traffic flow through a central point requires a hub NVA/firewall plus UDRs on both spokes pointing at it. That's the reference architecture used in the [`landing-zone`](../landing-zone/) example, and it's out of AZ-104's scope (more of an AZ-700/AZ-500 topic). AZ-104 only expects you to know peering itself, not build one.
- The UDR on spoke1 blocks `192.168.0.0/16` (`next_hop_type = "None"`, i.e. drop) purely to demonstrate that **routes act at the routing layer, independent of NSGs**. A resource in that CIDR would still be denied even if the NSG allowed it, and vice versa.
- Azure Bastion (even Basic SKU) bills hourly whether or not you're using it. Set `enable_bastion = false` in your tfvars if you only want to look at the topology.

⚠️ **Don't forget** to run `terraform destroy` when you're done.
