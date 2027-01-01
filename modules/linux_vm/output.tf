output "vm_id" {
  description = "ID completo da Virtual Machine Linux criada."
  value       = azurerm_linux_virtual_machine.linux_vm.id
}

output "vm_name" {
  description = "Nome da Virtual Machine Linux criada."
  value       = azurerm_linux_virtual_machine.linux_vm.name
}

output "nic_id" {
  description = "ID completo da Network Interface criada."
  value       = azurerm_network_interface.network_interface.id
}

output "nic_name" {
  description = "Nome da Network Interface criada."
  value       = azurerm_network_interface.network_interface.name
}

output "private_ip_address" {
  description = "Endereco IP privado atribuido a NIC da VM (usado na regra 1001 do NSG)."
  value       = azurerm_network_interface.network_interface.private_ip_address
}

output "public_ip_address" {
  description = "Endereco IP publico associado a VM, quando houver Public IP anexado."
  value       = azurerm_linux_virtual_machine.linux_vm.public_ip_address
}