terraform {
required_providers {
azurerm = { 
  source = "hashicorp/azurerm"
version = "4.37.0"
}
}
backend "azurerm"{
resource_group_name = "pk_rg"
storage_account_name = "pksstg11"
container_name = "tfstate"
key = "terraform.tfstate"
}
}
provider "azurerm"{
features {}
subscription_id ="16a05a8e-7ba4-486d-8521-57e717aedbbd"
}
resource "azurerm_resource_group" "rg_name" {
name = "rg_ram"
location = "east us"
}
resource "azurerm resource_group" "name" {
  name = "jairam"
  location = "west us"
}

resource "azurerm_storage_account" "stg_name" {
name = "storageramji"
resource_group_name = "rg_ram"
location = "east us"
account_tier = "Standard"
account_replication_type = "LRS"
depends_on = [ azurerm_resource_group.rg_name ]
}

resource "azurerm_virtual_network" "vnet_name" {
name = "vnet_ram"
resource_group_name = "rg_ram"
location ="east us"
address_space = ["10.0.0.0/16"]
depends_on = [ azurerm_resource_group.rg_name ]
}

resource "azurerm_subnet" "subnet_name" {
name = "subnet_ram"
resource_group_name = "rg_ram"
virtual_network_name = "vnet_ram"
address_prefixes =["10.0.1.0/24"]
depends_on = [ azurerm_virtual_network.vnet_name ]
}
resource "azurerm_network_interface" "nic_name" {
name = "nic_ram"
resource_group_name = "rg_ram"
location = "east us"

ip_configuration{
name = "internal"
subnet_id = azurerm_subnet.subnet_name.id
private_ip_address_allocation = "Dynamic" #Dynamic means "An IP is automatically assigned during creation of this Network Interface"; Static means "User supplied IP address will be used"
}
}
  resource "azurerm_linux_virtual_machine" "vm_name" {
name = "vm-ram"
resource_group_name = "rg_ram"
location = "east us"
size                = "Standard_F2"
admin_username      = "azureuser"
network_interface_ids = [azurerm_network_interface.nic_name.id]
disable_password_authentication = false
admin_password = "Password1234@"

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
  }
  output "vm_ip" {
  value = azurerm_linux_virtual_machine.vm_name.public_ip_address
}
