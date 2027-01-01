data "azurerm_client_config" "current_client" {}

module "resource_group" {
  source = "./modules/resource_group"

  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags
}

module "network" {
  source = "./modules/network"

  resource_group_name     = module.resource_group.resource_group_name
  location                = module.resource_group.resource_group_location
  vnet_name               = var.vnet_name
  vnet_address_space      = var.vnet_address_space
  subnet_name             = var.subnet_name
  subnet_address_prefixes = var.subnet_address_prefixes
  tags                    = var.tags
}

module "public_ip" {
  source = "./modules/public_ip"

  public_ip_name      = var.public_ip_name
  resource_group_name = module.resource_group.resource_group_name
  location            = module.resource_group.resource_group_location
  tags                = var.tags
}

module "key_vault" {
  source = "./modules/key_vault"

  key_vault_name              = var.key_vault_name
  name_suffix                 = var.key_vault_name_suffix
  resource_group_name         = module.resource_group.resource_group_name
  location                    = module.resource_group.resource_group_location
  tenant_id                   = data.azurerm_client_config.current_client.tenant_id
  assign_secrets_officer_role = var.assign_key_vault_secrets_officer_role
  rbac_admin_object_id        = data.azurerm_client_config.current_client.object_id
  secret_name                 = var.vm_password_secret_name
  secret_value                = var.vm_admin_password
  tags                        = var.tags
}

module "linux_vm" {
  source = "./modules/linux_vm"

  vm_name               = var.vm_name
  resource_group_name   = module.resource_group.resource_group_name
  location              = module.resource_group.resource_group_location
  subnet_id             = module.network.subnet_id
  public_ip_id          = module.public_ip.public_ip_id
  private_ip_allocation = var.vm_private_ip_allocation
  vm_size               = var.vm_size
  admin_username        = var.vm_admin_username
  admin_password        = module.key_vault.secret_value
  tags                  = var.tags
}

module "nsg" {
  source = "./modules/nsg"

  nsg_name              = var.nsg_name
  resource_group_name   = module.resource_group.resource_group_name
  location              = module.resource_group.resource_group_location
  associate_with_subnet = true
  subnet_id             = module.network.subnet_id

  security_rules = {
    allow-ssh-vm = {
      description                = "Permite SSH da origem autorizada para o IP privado da VM"
      priority                   = 1001
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "22"
      source_address_prefix      = var.allowed_ssh_source_cidr
      destination_address_prefix = module.linux_vm.private_ip_address
    }
  }

  tags = var.tags
}