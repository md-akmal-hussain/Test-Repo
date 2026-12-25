resource "azapi_resource" "vm" {
  for_each = {
    for k, v in var.linux_virtual_machines : k => v
    if try(v.vcpus_available, null) != null
  }

  type      = "Microsoft.Compute/virtualMachines@2024-07-01"
  name      = each.value.vm_name
  parent_id = data.azurerm_resource_group.rg[each.key].id
  location  = each.value.location

  body = {
    properties = {
      hardwareProfile = {
        vmSize = each.value.size
        vmSizeProperties = {
          vCPUsAvailable = each.value.vcpus_available
          vCPUsPerCore   = each.value.vcpus_per_core
        }
      }

      storageProfile = {
        imageReference = {
          publisher = each.value.sir_publisher
          offer     = each.value.sir_offer
          sku       = each.value.sir_sku
          version   = each.value.sir_version
        }
        osDisk = {
          caching      = each.value.os_disk_caching
          createOption = "FromImage"
          managedDisk = {
            storageAccountType = each.value.os_disk_storage_account_type
          }
        }
      }

      osProfile = {
        computerName  = each.value.vm_name
        adminUsername = each.value.admin_username
        customData = base64encode(<<-EOF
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
        linuxConfiguration = {
          disablePasswordAuthentication = each.value.disable_password_authentication
        }
      }

      networkProfile = {
        networkInterfaces = [
          {
            id = azurerm_network_interface.nic[each.key].id
            properties = {
              primary = true
            }
          }
        ]
      }
    }
  }

  sensitive_body = {
    properties = {
      osProfile = {
        adminPassword = each.value.admin_password
      }
    }
  }

  depends_on = [
    azurerm_network_interface_security_group_association.nic_nsg_assoc,
  ]
}
