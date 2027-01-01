variable "nsg_name" {
  description = "Nome do Network Security Group (NSG) a ser criado."
  type        = string

  validation {
    condition     = length(trimspace(var.nsg_name)) >= 0
    error_message = "O nome do NSG nao pode ser vazio."
  }
}

variable "resource_group_name" {
  description = "Nome do Resource Group onde o NSG sera criado."
  type        = string
}

variable "location" {
  description = "Regiao do Azure onde o NSG sera provisionado."
  type        = string
}

variable "associate_with_subnet" {
  description = "Define explicitamente se o NSG sera associado a subnet informada em subnet_id (valor conhecido no plan)."
  type        = bool
  default     = false
}

variable "subnet_id" {
  description = "ID completo da Subnet a ser associada ao NSG."
  type        = string
}

variable "security_rules" {
  description = "Lista de regras de seguranca a serem aplicadas no NSG."
  type = map(object({
    description                  = optional(string)
    priority                     = number
    direction                    = string
    access                       = string
    protocol                     = string
    source_port_range            = optional(string)
    source_port_ranges           = optional(list(string))
    destination_port_range       = optional(string)
    destination_port_ranges      = optional(list(string))
    source_address_prefix        = optional(string)
    source_address_prefixes      = optional(list(string))
    destination_address_prefix   = optional(string)
    destination_address_prefixes = optional(list(string))
  }))
  default = {}

  validation {
    condition = alltrue([
      for rule in values(var.security_rules) :
      rule.priority >= 100 && rule.priority <= 4096 &&
      contains(["Inbound", "Outbound"], rule.direction) &&
      contains(["Allow", "Deny"], rule.access) &&
      contains(["Tcp", "Udp", "Icmp", "Esp", "Ah", "*"], rule.protocol) &&
      (rule.description == null || length(rule.description) <= 140) &&
      !(rule.source_port_range != null && rule.source_port_ranges != null) &&
      (rule.destination_port_range != null) != (rule.destination_port_ranges != null) &&
      (rule.source_address_prefix != null) != (rule.source_address_prefixes != null) &&
      (rule.destination_address_prefix != null) != (rule.destination_address_prefixes != null)
    ])
    error_message = "Regra invalida em security_rules: confira priority (100 a 4096), direction (Inbound/Outbound), access (Allow/Deny), protocol (Tcp/Udp/Icmp/Esp/Ah/*), description (ate 140 chars) e defina exatamente um campo de porta de destino, origem e destino."
  }
}

variable "tags" {
  description = "Mapa de tags padrao aplicadas ao Network Security Group."
  type        = map(string)
  default     = {}
}