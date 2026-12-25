resource "azurerm_network_interface" "nic" {
  for_each = var.linux_virtual_machines

  name                = each.value.nic_name
  location            = each.value.location
  resource_group_name = each.value.rg_name

  ip_configuration {
    name                          = each.value.ip_config_name
    subnet_id                     = data.azurerm_subnet.subnet[each.key].id
    private_ip_address_allocation = each.value.private_ip_address_allocation
    public_ip_address_id          = data.azurerm_public_ip.pip[each.key].id
  }
}

resource "azurerm_network_security_group" "nsg" {
  for_each = var.linux_virtual_machines

  name                = each.value.nsg_name
  location            = each.value.location
  resource_group_name = each.value.rg_name

  security_rule {
    name                       = each.value.sr_name
    priority                   = each.value.sr_priority
    direction                  = each.value.sr_direction
    access                     = each.value.sr_access
    protocol                   = each.value.sr_protocol
    source_port_range          = each.value.sr_source_port_range
    destination_port_range     = each.value.sr_destination_port_range
    source_address_prefix      = each.value.sr_source_address_prefix
    destination_address_prefix = each.value.sr_destination_address_prefix
  }

  dynamic "security_rule" {
    for_each = try(each.value.sr_http_name, null) != null ? [1] : []
    content {
      name                       = each.value.sr_http_name
      priority                   = each.value.sr_http_priority
      direction                  = each.value.sr_http_direction
      access                     = each.value.sr_http_access
      protocol                   = each.value.sr_http_protocol
      source_port_range          = each.value.sr_http_source_port_range
      destination_port_range     = each.value.sr_http_destination_port_range
      source_address_prefix      = each.value.sr_http_source_address_prefix
      destination_address_prefix = each.value.sr_http_destination_address_prefix
    }
  }
}

resource "azurerm_network_interface_security_group_association" "nic_nsg_assoc" {
  for_each = var.linux_virtual_machines

  network_interface_id      = azurerm_network_interface.nic[each.key].id
  network_security_group_id = azurerm_network_security_group.nsg[each.key].id
}

resource "azurerm_linux_virtual_machine" "vm" {
  for_each = {
    for k, v in var.linux_virtual_machines : k => v
    if try(v.vcpus_available, null) == null
  }

  name                            = each.value.vm_name
  resource_group_name             = each.value.rg_name
  location                        = each.value.location
  size                            = each.value.size
  admin_username                  = each.value.admin_username
  admin_password                  = each.value.admin_password
  disable_password_authentication = each.value.disable_password_authentication
  custom_data = base64encode(<<-EOF
    #!/bin/bash
    set -e
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -y
    apt-get install -y nginx
    systemctl enable nginx
    systemctl start nginx
    echo "<h1>Welcome to Nginx on $(hostname)</h1>" > /var/www/html/index.html
  EOF
  )
  network_interface_ids = [
    azurerm_network_interface.nic[each.key].id,
  ]

  os_disk {
    caching              = each.value.os_disk_caching
    storage_account_type = each.value.os_disk_storage_account_type
  }

  source_image_reference {
    publisher = each.value.sir_publisher
    offer     = each.value.sir_offer
    sku       = each.value.sir_sku
    version   = each.value.sir_version
  }

  depends_on = [
    azurerm_network_interface_security_group_association.nic_nsg_assoc,
  ]
}
