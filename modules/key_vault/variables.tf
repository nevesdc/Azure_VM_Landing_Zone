variable "key_vault_name" {
  description = "Nome base do Azure Key Vault (ex.: kv-tflab01)."
  type        = string

  validation {
    condition     = length(trimspace(var.key_vault_name)) >= 3 && length(trimspace(var.key_vault_name)) <= 24
    error_message = "O nome base do Key Vault deve ter entre 3 e 24 caracteres."
  }
}

variable "name_suffix" {
  description = "Sufixo opcional de exatamente 4 digitos para evitar conflito global de nome (deixe vazio para usar o nome exato)."
  type        = string
  default     = ""

  validation {
    condition     = var.name_suffix == "" || can(regex("^[0-9]{4}$", var.name_suffix))
    error_message = "Informe uma string vazia ou exatamente 4 digitos numericos em name_suffix (ex.: 4821)."
  }
}

variable "resource_group_name" {
  description = "Nome do Resource Group onde o Key Vault sera criado."
  type        = string
}

variable "location" {
  description = "Regiao do Azure onde o Key Vault sera provisionado."
  type        = string
}

variable "tenant_id" {
  description = "Tenant ID do Microsoft Entra ID associado ao Key Vault."
  type        = string
}

variable "sku_name" {
  description = "SKU do Key Vault (standard ou premium)."
  type        = string
  default     = "standard"

  validation {
    condition     = contains(["standard", "premium"], var.sku_name)
    error_message = "Use standard ou premium em sku_name."
  }
}

variable "soft_delete_retention_days" {
  description = "Dias de retencao do Soft Delete (entre 7 e 90)."
  type        = number
  default     = 7

  validation {
    condition     = var.soft_delete_retention_days >= 7 && var.soft_delete_retention_days <= 90
    error_message = "O valor de soft_delete_retention_days deve estar entre 7 e 90 dias."
  }
}

variable "purge_protection_enabled" {
  description = "Habilita protecao contra exclusao definitiva (recomendado true em producao; false em lab)."
  type        = bool
  default     = false
}

variable "public_network_access_enabled" {
  description = "Permite acesso ao Key Vault via rede publica (necessario para Terraform local sem Private Endpoint)."
  type        = bool
  default     = true
}

variable "assign_secrets_officer_role" {
  description = "Define se o modulo atribui automaticamente a role Key Vault Secrets Officer para rbac_admin_object_id."
  type        = bool
  default     = true
}

variable "rbac_admin_object_id" {
  description = "Object ID (Entra ID) da identidade que gerenciara os segredos do Key Vault."
  type        = string
  default     = null
}

variable "secret_name" {
  description = "Nome do segredo que armazenara a senha administrativa da VM Linux."
  type        = string
  default     = "vm-admin-password"

  validation {
    condition     = can(regex("^[a-zA-Z0-9-]+$", var.secret_name))
    error_message = "O nome do segredo no Key Vault deve conter apenas letras, numeros e hifens."
  }
}

variable "secret_value" {
  description = "Valor sensivel da senha administrativa da VM Linux a ser gravada no Key Vault."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.secret_value) >= 12
    error_message = "A senha da VM Linux no Azure deve ter no minimo 12 caracteres."
  }
}

variable "tags" {
  description = "Mapa de tags padrao aplicadas ao Key Vault."
  type        = map(string)
  default     = {}
}