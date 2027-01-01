variable "location" {
  description = "Regiao padrao do Azure para todos os recursos do LAB_ALE01."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Nome do Resource Group principal do laboratorio."
  type        = string
  default     = "rg-tflab01"
}

variable "vnet_name" {
  description = "Nome da Virtual Network."
  type        = string
  default     = "vnet-tflab01"
}

variable "vnet_address_space" {
  description = "Blocos CIDR da Virtual Network."
  type        = list(string)
  default     = ["10.10.0.0/16"]
}

variable "subnet_name" {
  description = "Nome da Subnet principal."
  type        = string
  default     = "sub-tflab01"
}

variable "subnet_address_prefixes" {
  description = "Prefixos CIDR da Subnet principal."
  type        = list(string)
  default     = ["10.10.1.0/24"]
}

variable "public_ip_name" {
  description = "Nome do Public IP da VM Linux."
  type        = string
  default     = "pip-tflinux01"
}

variable "key_vault_name" {
  description = "Nome base do Azure Key Vault."
  type        = string
  default     = "kv-tflab01"
}

variable "key_vault_name_suffix" {
  description = "Sufixo opcional de 4 digitos para o Key Vault (deixe vazio para tentar kv-tflab01 exato)."
  type        = string
  default     = ""
}

variable "assign_key_vault_secrets_officer_role" {
  description = "Atribui automaticamente Key Vault Secrets Officer ao Service Principal executor."
  type        = bool
  default     = true
}

variable "vm_password_secret_name" {
  description = "Nome do segredo que armazenara a senha da VM no Key Vault."
  type        = string
  default     = "vm-admin-password"
}

variable "vm_admin_password" {
  description = "Senha administrativa da VM Linux (fornecida via secrets.auto.tfvars ou TF_VAR_vm_admin_password)."
  type        = string
  sensitive   = true
}

variable "vm_name" {
  description = "Nome da maquina virtual Ubuntu Linux."
  type        = string
  default     = "tflinux01"
}

variable "vm_size" {
  description = "Tamanho (SKU) da maquina virtual Linux."
  type        = string
  default     = "Standard_B2s"
}

variable "vm_admin_username" {
  description = "Usuario administrador da VM Linux."
  type        = string
  default     = "azureuser"
}

variable "vm_private_ip_allocation" {
  description = "Metodo de alocacao do IP privado na NIC da VM (Dynamic ou Static)."
  type        = string
  default     = "Dynamic"
}

variable "nsg_name" {
  description = "Nome do Network Security Group associado a subnet."
  type        = string
  default     = "nsg-tflab01"
}

variable "allowed_ssh_source_cidr" {
  description = "Endereco IP ou bloco CIDR autorizado a acessar a porta 22 via SSH (ex.: 203.0.113.10/32)."
  type        = string
}

variable "tags" {
  description = "Tags padrao aplicadas aos recursos do laboratorio."
  type        = map(string)
  default = {
    environment = "lab"
    project     = "LAB_ALE01"
    managed_by  = "terraform"
  }
}