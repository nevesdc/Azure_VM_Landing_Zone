output "key_vault_id" {
  description = "ID completo do Key Vault criado."
  value       = azurerm_key_vault.key_vault.id
}

output "key_vault_name" {
  description = "Nome efetivo do Key Vault criado (com ou sem sufixo)."
  value       = azurerm_key_vault.key_vault.name
}

output "key_vault_uri" {
  description = "URI do cofre no Azure."
  value       = azurerm_key_vault.key_vault.vault_uri
}

output "secret_id" {
  description = "ID completo do segredo da VM criado no Key Vault."
  value       = azurerm_key_vault_secret.vm_admin_password.id
}

output "secret_name" {
  description = "Nome do segredo armazenado no Key Vault."
  value       = azurerm_key_vault_secret.vm_admin_password.name
}

output "secret_value" {
  description = "Valor sensivel do segredo gravado no Key Vault para consumo pelo modulo linux_vm."
  value       = azurerm_key_vault_secret.vm_admin_password.value
  sensitive   = true
}