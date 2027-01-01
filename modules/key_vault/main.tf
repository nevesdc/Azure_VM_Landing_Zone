locals {
  effective_key_vault_name = var.name_suffix != "" ? "${var.key_vault_name}-${var.name_suffix}" : var.key_vault_name
}

resource "azurerm_key_vault" "key_vault" {
  name                          = local.effective_key_vault_name
  location                      = var.location
  resource_group_name           = var.resource_group_name
  tenant_id                     = var.tenant_id
  sku_name                      = var.sku_name
  rbac_authorization_enabled    = true
  soft_delete_retention_days    = var.soft_delete_retention_days
  purge_protection_enabled      = var.purge_protection_enabled
  public_network_access_enabled = var.public_network_access_enabled
  tags                          = var.tags

  lifecycle {
    precondition {
      condition     = length(local.effective_key_vault_name) >= 3 && length(local.effective_key_vault_name) <= 24
      error_message = "O nome final do Key Vault (incluindo o sufixo) deve ter entre 3 e 24 caracteres."
    }
  }
}

resource "azurerm_role_assignment" "secrets_officer" {
  count                = var.assign_secrets_officer_role ? 1 : 0
  scope                = azurerm_key_vault.key_vault.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = var.rbac_admin_object_id

  lifecycle {
    precondition {
      condition     = var.rbac_admin_object_id != null && length(trimspace(var.rbac_admin_object_id)) > 0
      error_message = "Informe rbac_admin_object_id quando assign_secrets_officer_role for true."
    }
  }
}

resource "azurerm_key_vault_secret" "vm_admin_password" {
  name         = var.secret_name
  value        = var.secret_value
  key_vault_id = azurerm_key_vault.key_vault.id

  depends_on = [azurerm_role_assignment.secrets_officer]
}