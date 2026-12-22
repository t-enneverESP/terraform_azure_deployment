terraform {
  required_providers {
    azurerm = {
      source           = "hashicorp/azurerm"
      version          = "5.13.0"
     
    }
  }
}

# Configure the Microsoft Azure Provider
provider "azurerm" {
  features {}


}

resource "azurerm_resource_group" "rg-build-travis" {
  name     = "rg-build-travis"
  location = "spaincentral"
  tags = {
    environment = "building"
  }
}

resource "azurerm_storage_account" "st-build-travis" {
  name                     = "stbuildtravis"
  resource_group_name      = azurerm_resource_group.rg-build-travis.name
  location                 = azurerm_resource_group.rg-build-travis.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  tags = {
    environment = "building"
  }

}
resource "azurerm_virtual_network" "vnet-build-travis" {
  name                = "vnet-build-travis"
  location            = azurerm_resource_group.rg-build-travis.location
  resource_group_name = azurerm_resource_group.rg-build-travis.name
  address_space       = ["10.0.0.0/16"]
  tags = {
    environment = "building"
  }
}
resource "azurerm_subnet" "sn-build-travis" {
  name                 = "subnet-build-travis"
  resource_group_name  = azurerm_resource_group.rg-build-travis.name
  virtual_network_name = azurerm_virtual_network.vnet-build-travis.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_public_ip" "pip-build-travis" {
  name                = "buildingpip"
  location            = azurerm_resource_group.rg-build-travis.location
  resource_group_name = azurerm_resource_group.rg-build-travis.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags = {
    environment = "building"
  }
}

resource "azurerm_network_security_group" "nsg-build-travis" {
  name                = "buildingnsg"
  location            = azurerm_resource_group.rg-build-travis.location
  resource_group_name = azurerm_resource_group.rg-build-travis.name

  security_rule {
    name                       = "SSH"
    priority                   = 1001
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.my_ip
    destination_address_prefix = "*"
  }

  tags = {
    environment = "building"
  }
}

resource "azurerm_network_interface" "nic-build-travis" {
  name                = "buildingnic"
  location            = azurerm_resource_group.rg-build-travis.location
  resource_group_name = azurerm_resource_group.rg-build-travis.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.sn-build-travis.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pip-build-travis.id
  }

  tags = {
    environment = "building"
  }
}

resource "azurerm_network_interface_security_group_association" "nsg_assoc-build-travis" {
  network_interface_id      = azurerm_network_interface.nic-build-travis.id
  network_security_group_id = azurerm_network_security_group.nsg-build-travis.id
}

resource "azurerm_linux_virtual_machine" "vm-build-travis" {
  name                = "buildingvm"
  resource_group_name = azurerm_resource_group.rg-build-travis.name
  location            = azurerm_resource_group.rg-build-travis.location
  size                = "Standard_B2ats_v2"
  admin_username      = "azureuser"

  network_interface_ids = [azurerm_network_interface.nic-build-travis.id]

  admin_ssh_key {
    username   = "azureuser"
    public_key = file("C:\\Users\\Travis\\Documents\\Studies\\terraform_build_travis\\sshk.txt.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  tags = {
    environment = "building"
  }
}

output "vm_public_ip" {
  value = azurerm_public_ip.pip-build-travis.ip_address
}

variable "my_ip" {
  type = string
}