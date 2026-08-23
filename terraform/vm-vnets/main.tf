# Azure provider
terraform {
  required_version = ">= 1.9"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.1"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id

  # v5 no longer auto-registers resource providers by default (it used to register
  # ~60 of them). "core" covers Compute/Network/Storage, which is all this example needs.
  resource_provider_registrations = "core"
}

locals {
  # Convert location names to valid resource name codes
  location1_code = replace(lower(var.location1), " ", "")
  location2_code = replace(lower(var.location2), " ", "")
}

# Resource group VM1
resource "azurerm_resource_group" "vm1_rg" {
  name     = "rg-${var.vm1_name}-${local.location1_code}"
  location = var.location1

  tags = {
    Environment = var.environment
    Project     = "VNet-Playground"
  }
}

# Resource group VM2
resource "azurerm_resource_group" "vm2_rg" {
  name     = "rg-${var.vm2_name}-${local.location2_code}"
  location = var.location2

  tags = {
    Environment = var.environment
    Project     = "VNet-Playground"
  }
}

# VNET vm1
resource "azurerm_virtual_network" "vm1_vnet" {
  name                = "vnet-${var.vm1_name}"
  address_space       = [var.vm1_vnet_cidr]
  location            = azurerm_resource_group.vm1_rg.location
  resource_group_name = azurerm_resource_group.vm1_rg.name

  tags = {
    Environment = var.environment
    Project     = "VNet-Playground"
  }
}

# VNET vm2
resource "azurerm_virtual_network" "vm2_vnet" {
  name                = "vnet-${var.vm2_name}"
  address_space       = [var.vm2_vnet_cidr]
  location            = azurerm_resource_group.vm2_rg.location
  resource_group_name = azurerm_resource_group.vm2_rg.name

  tags = {
    Environment = var.environment
    Project     = "VNet-Playground"
  }
}

# Subnet VM1
resource "azurerm_subnet" "vm1_subnet" {
  name                 = "subnet-${var.vm1_name}"
  resource_group_name  = azurerm_resource_group.vm1_rg.name
  virtual_network_name = azurerm_virtual_network.vm1_vnet.name
  address_prefixes     = [var.vm1_subnet_cidr]
}

# Subnet VM2
resource "azurerm_subnet" "vm2_subnet" {
  name                 = "subnet-${var.vm2_name}"
  resource_group_name  = azurerm_resource_group.vm2_rg.name
  virtual_network_name = azurerm_virtual_network.vm2_vnet.name
  address_prefixes     = [var.vm2_subnet_cidr]
}

# NSG VM1
resource "azurerm_network_security_group" "vm1_nsg" {
  name                = "nsg-${var.vm1_name}"
  location            = azurerm_resource_group.vm1_rg.location
  resource_group_name = azurerm_resource_group.vm1_rg.name

  security_rule {
    name                       = "SSH"
    priority                   = 1001
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "RDP"
    priority                   = 1002
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "HTTP"
    priority                   = 1003
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = {
    Environment = var.environment
    Project     = "VNet-Playground"
  }
}

# NSG VM2
resource "azurerm_network_security_group" "vm2_nsg" {
  name                = "nsg-${var.vm2_name}"
  location            = azurerm_resource_group.vm2_rg.location
  resource_group_name = azurerm_resource_group.vm2_rg.name

  security_rule {
    name                       = "SSH"
    priority                   = 1001
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "RDP"
    priority                   = 1002
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "HTTP"
    priority                   = 1003
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = {
    Environment = var.environment
    Project     = "VNet-Playground"
  }
}

# Link NSG to the Subnets (vm1)
resource "azurerm_subnet_network_security_group_association" "vm1_nsg_association" {
  subnet_id                 = azurerm_subnet.vm1_subnet.id
  network_security_group_id = azurerm_network_security_group.vm1_nsg.id
}

# Link NSG to the Subnets (vm2)
resource "azurerm_subnet_network_security_group_association" "vm2_nsg_association" {
  subnet_id                 = azurerm_subnet.vm2_subnet.id
  network_security_group_id = azurerm_network_security_group.vm2_nsg.id
}

# Public IP for VM1
resource "azurerm_public_ip" "vm1_public_ip" {
  name                = "pip-${var.vm1_name}"
  resource_group_name = azurerm_resource_group.vm1_rg.name
  location            = azurerm_resource_group.vm1_rg.location
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = {
    Environment = var.environment
    Project     = "VNet-Playground"
  }
}

# Public IP for VM2
resource "azurerm_public_ip" "vm2_public_ip" {
  name                = "pip-${var.vm2_name}"
  resource_group_name = azurerm_resource_group.vm2_rg.name
  location            = azurerm_resource_group.vm2_rg.location
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = {
    Environment = var.environment
    Project     = "VNet-Playground"
  }
}

# NIC for VM1
resource "azurerm_network_interface" "vm1_nic" {
  name                = "nic-${var.vm1_name}"
  location            = azurerm_resource_group.vm1_rg.location
  resource_group_name = azurerm_resource_group.vm1_rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.vm1_subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm1_public_ip.id
  }

  tags = {
    Environment = var.environment
    Project     = "VNet-Playground"
  }
}

# NIC for VM2
resource "azurerm_network_interface" "vm2_nic" {
  name                = "nic-${var.vm2_name}"
  location            = azurerm_resource_group.vm2_rg.location
  resource_group_name = azurerm_resource_group.vm2_rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.vm2_subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm2_public_ip.id
  }

  tags = {
    Environment = var.environment
    Project     = "VNet-Playground"
  }
}

# VM1
resource "azurerm_linux_virtual_machine" "vm1" {
  name                = var.vm1_name
  resource_group_name = azurerm_resource_group.vm1_rg.name
  location            = azurerm_resource_group.vm1_rg.location
  size                = var.vm_size
  admin_username      = var.admin_username

  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.vm1_nic.id,
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  tags = {
    Environment = var.environment
    Project     = "VNet-Playground"
  }
}

# VM2
resource "azurerm_linux_virtual_machine" "vm2" {
  name                = var.vm2_name
  resource_group_name = azurerm_resource_group.vm2_rg.name
  location            = azurerm_resource_group.vm2_rg.location
  size                = var.vm_size
  admin_username      = var.admin_username

  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.vm2_nic.id,
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  tags = {
    Environment = var.environment
    Project     = "VNet-Playground"
  }
}
