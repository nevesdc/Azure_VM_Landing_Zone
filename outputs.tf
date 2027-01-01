output "resource_group_name" {
  description = "Nome do Resource Group criado."
  value       = module.resource_group.resource_group_name
}

output "vnet_name" {
  description = "Nome da Virtual Network criada."
  value       = module.network.vnet_name
}

output "subnet_name" {
  description = "Nome da Subnet criada."
  value       = module.network.subnet_name
}

output "key_vault_name" {
  description = "Nome efetivo do Key Vault criado."
  value       = module.key_vault.key_vault_name
}

output "key_vault_uri" {
  description = "URI do Azure Key Vault."
  value       = module.key_vault.key_vault_uri
}

output "vm_name" {
  description = "Nome da VM Linux criada."
  value       = module.linux_vm.vm_name
}

output "vm_private_ip_address" {
  description = "Endereco IP privado dinamico atribuido a NIC da VM."
  value       = module.linux_vm.private_ip_address
}

output "vm_public_ip_address" {
  description = "Endereco IP publico estatico associado a VM."
  value       = module.public_ip.public_ip_address
}

output "nsg_name" {
  description = "Nome do Network Security Group associado a subnet."
  value       = module.nsg.nsg_name
}

output "ssh_connection_command" {
  description = "Comando SSH pronto para conectar na VM apos o apply."
  value       = "ssh ${var.vm_admin_username}@${module.public_ip.public_ip_address}"
}