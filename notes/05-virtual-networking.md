[← Back to home](../README.md)

# Virtual Networking

Exam domain 4: **Implement and manage virtual networking** (15-20%).

## Virtual Networks (VNet)

- Free choice of subnet layout within a VNet
- Everything within one VNet can communicate by default
- VNets are region-bound
- At least 1 subnet is required
- Address space = CIDR
- Special subnet names:
  - Bastion → `AzureBastionSubnet`
  - Gateway → `AzureGatewaySubnet`
  - Firewall → `AzureFirewallSubnet` (and `AzureFirewallManagementSubnet` for forced-tunneling deployments)

## Public IP Addresses

- **Standard SKU only**, Basic SKU public IPs were fully retired on September 30, 2025. Standard SKU is secure-by-default (closed unless an NSG explicitly allows traffic) and zone-redundant.
- Static or dynamic allocation (Standard SKU public IPs are effectively always static in practice).

## ExpressRoute

- Private connection via a partner ISP into Azure
- Lower latency, higher cost, higher security than a site-to-site VPN

## Routing Preferences

- **Microsoft network:** via the Azure backbone (more expensive)
- **Internet routing:** via ISP → public exchange → Azure

## Network Security Groups (NSG)

- Filter traffic at the subnet or NIC level
- Both levels must allow traffic for it to pass
- Lower priority number = higher precedence
- "Effective security rules" shows the cumulative effect of NSGs + platform rules on a NIC

## Application Security Groups (ASG)

- Assign labels to resources (e.g., `web`) for automatic rules on ports 80 & 443
- Combine with NSGs
- Multiple ASGs per resource are possible

## Azure Bastion

- Browser-based RDP/SSH access to VMs via the Portal, without exposing a public IP on the VM itself
- Deployed into the dedicated `AzureBastionSubnet` (minimum `/26`)
- Standard/Premium SKU adds native client support, IP-based connection, session recording, and shareable links

## Azure DNS

- Every tenant gets a `.onmicrosoft.com` domain
- Record sets = multiple records per zone (max. 20 per set by default)
- Private DNS zones can be linked to VNets

## Intersite Connectivity

- Resource Group → VNet → Subnet
- VNet Peering:
  - Regional or global
  - Cross-tenant or cross-subscription possible
  - Two peering links required (A→B, B→A)
  - No overlapping IP ranges
  - Global peering incurs egress costs
- Gateway transit: shared access via one VPN gateway
- Hub-spoke model and service chaining supported; see the [`hub-spoke-network`](../terraform/hub-spoke-network/) Terraform example
- User-defined routes (UDRs) are set at the subnet level

## Endpoints

- **Service Endpoints:** extend a VNet's identity to a PaaS service over the Azure backbone, but the PaaS resource keeps a public IP
- **Private Link / Private Endpoint:** attach a private IP (from your own VNet) directly to a PaaS service, traffic never touches the public internet
- **Route Tables:** custom routes per subnet, e.g. to force traffic through a firewall/NVA (forced tunneling)

## Load Balancing

| Type | Layer | Scope | Use case |
|------|-------|-------|----------|
| **Application Gateway** | L7 (HTTP/S) | Regional | Web apps, WAF |
| **Front Door** | L7 (HTTP/S) | Global | Web content distribution |
| **Load Balancer** | L4 (TCP/UDP) | Regional | VMs, VMSS |
| **Traffic Manager** | DNS | Global | Anything (geo-routing/failover) |

- **Standard SKU Load Balancer** (the only SKU still available since Basic retired):
  - Up to 5000 backend instances
  - Zone-redundant, secure-by-default (needs an explicit NSG rule to allow traffic)
- **Load Balancer Rules:** define ports, backend pools, health probes

See the [`load-balancer-vmss`](../terraform/load-balancer-vmss/) Terraform example for a Standard Load Balancer in front of a Linux VM Scale Set.

## Network Watcher

- Diagnose and monitor network traffic, latency, packet loss, NSG rules
- Key tools: **IP flow verify**, **Next hop**, **Connection troubleshoot**, **Effective security rules**, **NSG/VNet flow logs**, **Connection monitor**

## Simulator-relevant details

- Create a VNet peering between two networks
- Configure public access to a VM (and correctly explain why it needs Standard, not Basic, SKUs)
- Build an NSG rule set and verify it with "effective security rules"
- Configure a private endpoint for a PaaS service
