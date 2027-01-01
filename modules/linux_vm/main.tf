locals {
  effective_nic_name = coalesce(var.nic_name, "nic-${var.vm_name}")
}

resource "azurerm_network_interface" "network_interface" {
  name                = local.effective_nic_name
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  ip_configuration {
    name                          = "ipconfig-${var.vm_name}"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = var.private_ip_allocation
    private_ip_address            = var.private_ip_allocation == "Static" ? var.private_ip_address : null
    public_ip_address_id          = var.public_ip_id
  }

  lifecycle {
    precondition {
      condition     = var.private_ip_allocation == "Dynamic" || (var.private_ip_address != null && length(trimspace(var.private_ip_address)) > 0)
      error_message = "Informe private_ip_address quando private_ip_allocation for Static."
    }
  }
}

resource "azurerm_linux_virtual_machine" "linux_vm" {
  name                            = var.vm_name
  resource_group_name             = var.resource_group_name
  location                        = var.location
  size                            = var.vm_size
  admin_username                  = var.admin_username
  admin_password                  = var.admin_password
  disable_password_authentication = false
  network_interface_ids           = [azurerm_network_interface.network_interface.id]
  tags                            = var.tags

  os_disk {
    name                 = "osdisk-${var.vm_name}"
    caching              = var.os_disk_caching
    storage_account_type = var.os_disk_storage_account_type
  }

  source_image_reference {
    publisher = var.source_image_reference.publisher
    offer     = var.source_image_reference.offer
    sku       = var.source_image_reference.sku
    version   = var.source_image_reference.version
  }
}