
# module "rg" {
#   source = "../../modules/azurerm_resource_group"
#   rgname = var.rgname
#   }


module "rg1" {
  source   = "../../modules/azurerm_resource_group"
  #for_each = var.rgname
  rgname = {
    rg1 = {
      name     = "ind_devops"
      location = "central india"
    }
    rg2 = {
      name     = "ind_devops_02"
      location = "east us"
    }
  }
}

module "vnet" {
  source   = "../../modules/azurerm_virtual_network"
  depends_on = [ module.rg1 ]
  #for_each = var.vnet
  vnet = {
    v1 = {
      name                = "vnet001"
      location            = "central india"
      resource_group_name = "ind_devops"
      address_space       = ["10.0.0.0/22"]
    }
  }

}

module "subnet" {
  source   = "../../modules/azurerm_subnet"
  depends_on = [ module.rg1,module.vnet ]
  ##for_each = var.subnet
  subnet = {
    s1 = {
      name                 = "subnet01"
      resource_group_name  = "ind_devops"
      virtual_network_name = "vnet001"
      address_prefixes     = ["10.0.1.0/24"]
    }
  }
}

module "vm" {
  source   = "../../modules/azurerm_virtual_machine"
  depends_on = [ module.rg1,module.subnet,module.vnet ]
  #for_each = var.vms
  vms = {
    vm1 = {
      name                 = "nic01"
      location             = "central india"
      resource_group_name  = "ind_devops"
      subnet_id            = module.subnet.subnet["s1"]

      vmname               = "vm001"
      size                 = "Standard_F2"
      caching              = "ReadWrite"
      storage_account_type = "Standard_LRS"
      publisher            = "Canonical"
      offer                = "0001-com-ubuntu-server-jammy"
      sku                  = "22_04-lts"
      version              = "latest"
      vmpasswrod           = "Ipmith@123456"
      vmusername           = "vmadmin"
    }
  }
}