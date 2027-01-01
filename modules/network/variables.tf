variable "resource_group_name" {
  description = "Nome do Resource Group onde a VNet e a Subnet serao criadas."
  type        = string
}

variable "location" {
  description = "Regiao do Azure para provisionamento da VNet."
  type        = string
}

variable "vnet_name" {
  description = "Nome da Virtual Network."
  type        = string
}

variable "vnet_address_space" {
  description = "Lista de blocos CIDR da Virtual Network."
  type        = list(string)

  validation {
    condition     = length(var.vnet_address_space) > 0
    error_message = "Informe ao menos um bloco CIDR em vnet_address_space."
  }
}

variable "subnet_name" {
  description = "Nome da Subnet dentro da Virtual Network."
  type        = string
}

variable "subnet_address_prefixes" {
  description = "Lista de prefixos CIDR da Subnet."
  type        = list(string)

  validation {
    condition     = length(var.subnet_address_prefixes) > 0
    error_message = "Informe ao menos um prefixo CIDR em subnet_address_prefixes."
  }
}

variable "tags" {
  description = "Mapa de tags padrao aplicadas a Virtual Network."
  type        = map(string)
  default     = {}
}