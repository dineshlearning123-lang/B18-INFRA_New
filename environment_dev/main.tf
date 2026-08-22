module "rg" {
  source = "../child_module/azurerm_resource_group"
  rgs    = var.resource_groups
}

module "vnet" {
  depends_on = [module.rg]
  source     = "../child_module/azurerm_virtual_network"
  vnets      = var.virtual_network
}

module "subnet" {
  depends_on = [module.vnet]
  source     = "../child_module/azrurerm_subnet"
  subnets    = var.snets
}

module "public_ip" {
  depends_on = [module.rg]
  source     = "../child_module/azurerm_public_ip"
  pips       = var.vms
}

module "nic" {
  depends_on = [module.subnet, module.public_ip]
  source     = "../child_module/azurerm_network_interface"
  nics = {
    for k, v in var.vms : k => merge(v, {
      subnet_id            = data.azurerm_subnet.subnet[k].id
      public_ip_address_id = data.azurerm_public_ip.pip[k].id
    })
  }
}

module "vm" {
  depends_on = [module.nic]
  source     = "../child_module/azurerm_virtual_machine"
  vms = {
    for k, v in var.vms : k => merge(v, {
      network_interface_ids = [data.azurerm_network_interface.nic[k].id]
    })
  }
}