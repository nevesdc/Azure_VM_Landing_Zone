variable "public_ip_name" {
  description = "The name of the public IP address"
  type        = string

  validation {
    condition     = length(trimspace(var.public_ip_name)) > 0
    error_message = "The public IP name must not be empty."
  }
}

variable "resource_group_name" {
  description = "The name of the resource group where the public IP address will be created"
  type        = string
}

variable "location" {
  description = "The Azure region where the public IP address will be created"
  type        = string
}

variable "sku" {
  description = "The SKU of the public IP address (Basic or Standard)"
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Basic", "Standard"], var.sku)
    error_message = "The SKU must be either 'Basic' or 'Standard'O SKU Basic nao e mais permitido para novos recursos.."
  }
}

variable "allocation_method" {
  description = "The allocation method of the public IP address"
  type        = string
  default     = "Static"

  validation {
    condition     = var.allocation_method == "Static"
    error_message = "SKUs Standard e StandardV2 exigem allocation_method igual a Static."
  }
}

variable "ip_version" {
  description = "The IP version of the public IP address (IPv4 or IPv6)"
  type        = string
  default     = "IPv4"

  validation {
    condition     = contains(["IPv4", "IPv6"], var.ip_version)
    error_message = "The IP version must be either 'IPv4' or 'IPv6'."
  }
}

variable "zones" {
  description = "A list of availability zones for the public IP address"
  type        = list(string)
  default     = null
}

variable "domain_name_label" {
  description = "The domain name label for the public IP address"
  type        = string
  default     = null
}

variable "tags" {
  description = "A map of tags to assign to the public IP address"
  type        = map(string)
  default     = {}
}