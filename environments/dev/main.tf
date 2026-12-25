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

