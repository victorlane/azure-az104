# Standard Load Balancer + VM Scale Set

**AZ-104 topics:** [Virtual Networking](../../notes/05-virtual-networking.md) (Standard Load Balancer, NSGs, NAT Gateway), [Compute and Deployment](../../notes/04-compute-and-deployment.md) (VM Scale Sets, autoscale).

Deploys a Standard SKU Load Balancer distributing HTTP traffic across a Linux VM Scale Set running nginx, with CPU-based autoscale and a NAT Gateway for outbound internet access.

## What gets created?

- **Resource Group**, **VNet**, **Subnet**
- **NSG**: allows inbound HTTP (80) from the internet and the `AzureLoadBalancer` health-probe tag; everything else denied by default
- **NAT Gateway** (Standard SKU) for outbound internet access from the VMSS instances
- **Standard Load Balancer**: frontend public IP, backend pool, HTTP health probe, load balancing rule (80 → 80)
- **Linux VM Scale Set**: Ubuntu 24.04, `Rolling` upgrade mode tied to the LB health probe, cloud-init installs nginx
- **Autoscale setting**: scale out at >70% average CPU, scale in at <20%, bounded by `autoscale_min`/`autoscale_max`

## Prerequisites

1. Azure CLI installed and logged in
2. Terraform 1.9+
3. SSH key pair for VMSS instance access
4. A region that supports availability zones (West Europe does) if you keep the default `zones`

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars: set subscription_id and ssh_public_key

terraform init
terraform plan
terraform apply
```

Then browse to `http://$(terraform output -raw load_balancer_public_ip)` and refresh a few times. You should see the hostname change as the Load Balancer distributes across instances.

## Notes

- **Why the NAT Gateway?** A Standard Load Balancer does *not* give backend-pool VMs default outbound internet access, unlike the now-retired Basic SKU. Without the NAT Gateway (or an explicit LB outbound rule), the VMSS instances here wouldn't be able to reach Ubuntu's package mirrors during cloud-init. This is a common real-world (and exam) gotcha.
- The NSG must explicitly allow the `AzureLoadBalancer` service tag, or the health probe can't reach the instances and the LB will mark everything unhealthy, Standard SKU is secure-by-default, Basic wasn't.
- To watch autoscale in action, SSH in (via a jump box or Bastion; see [`hub-spoke-network`](../hub-spoke-network/)) and run a CPU stress tool, or lower `threshold` in `azurerm_monitor_autoscale_setting` temporarily.

⚠️ **Don't forget** to run `terraform destroy` when you're done.
