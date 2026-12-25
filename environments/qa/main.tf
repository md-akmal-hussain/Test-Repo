module "resource_groups" {
  source          = "../../modules/azurerm_resource_group"
  resource_groups = var.resource_groups
}

module "virtual_networks" {
  source           = "../../modules/azurerm_virtual_network"
  virtual_networks = var.virtual_networks

  depends_on = [module.resource_groups]
}

module "subnets" {
  source  = "../../modules/azurerm_subnet"
  subnets = var.subnets

  depends_on = [module.virtual_networks]
}

module "public_ips" {
  source     = "../../modules/azurerm_public_ip"
  public_ips = var.public_ips

  depends_on = [module.resource_groups]
}

module "linux_virtual_machines" {
  source                 = "../../modules/azurerm_linux_virtual_machine"
  linux_virtual_machines = var.linux_virtual_machines

  depends_on = [module.subnets, module.public_ips]
}

import {
  to = module.linux_virtual_machines.azurerm_network_interface_security_group_association.nic_nsg_assoc["vm1"]
  id = "/subscriptions/fbeab43d-0bf1-4eb0-9adf-3c307a02d598/resourceGroups/Nextop-env-qa-RG/providers/Microsoft.Network/networkInterfaces/Nextop-env-qa-NIC|/subscriptions/fbeab43d-0bf1-4eb0-9adf-3c307a02d598/resourceGroups/Nextop-env-qa-RG/providers/Microsoft.Network/networkSecurityGroups/Nextop-env-qa-NSG"
}
