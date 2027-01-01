resource "azurerm_public_ip" "public_ip" {
  name                = var.public_ip_name
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = var.sku
  allocation_method   = var.allocation_method
  ip_version          = var.ip_version
  zones               = var.zones
  domain_name_label   = var.domain_name_label
  tags                = var.tags

  lifecycle {
    create_before_destroy = true
  }
}