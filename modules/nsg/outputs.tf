output "nsg_id" {
  description = "ID completo do Network Security Group criado."
  value       = azurerm_network_security_group.network_security_group.id
}

output "nsg_name" {
  description = "Nome do Network Security Group criado."
  value       = azurerm_network_security_group.network_security_group.name
}

output "security_rule_ids" {
  description = "Mapa com o ID de cada regra criada no NSG (chave = nome da regra)."
  value = {
    for rule_name, rule in azurerm_network_security_rule.security_rule :
    rule_name => rule.id
  }
}

output "subnet_association_id" {
  description = "ID da associacao do NSG com a Subnet (null caso subnet_id nao tenha sido informado)."
  value       = try(azurerm_subnet_network_security_group_association.subnet_association[0].id, null)
}