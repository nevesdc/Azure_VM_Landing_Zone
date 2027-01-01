variable "vm_name" {
  description = "Nome da VM a ser criada."
  type        = string

  validation {
    condition     = length(trimspace(var.vm_name)) > 0 && length(trimspace(var.vm_name)) <= 64
    error_message = "O nome da VM Linux deve ter entre 1 e 64 caracteres."
  }
}

variable "nic_name" {
  description = "Nome da NIC a ser criada para a VM."
  type        = string
  default     = "null"
}

variable "resource_group_name" {
  description = "Nome do Resource Group onde a VM sera criada."
  type        = string
}

variable "location" {
  description = "Regiao do Azure onde a VM sera provisionada."
  type        = string
}

variable "subnet_id" {
  description = "ID completo da Subnet onde a NIC da VM sera criada."
  type        = string
}

variable "public_ip_id" {
  description = "ID completo do Public IP a ser associado a NIC da VM (null caso nao queira associar)."
  type        = string
  default     = null
}

variable "private_ip_allocation" {
  description = "Metodo de alocacao do IP privado da NIC da VM (Dynamic ou Static)."
  type        = string
  default     = "Dynamic"

  validation {
    condition     = contains(["Dynamic", "Static"], var.private_ip_allocation)
    error_message = "O metodo de alocacao do IP privado deve ser Dynamic ou Static."
  }
}

variable "private_ip_address" {
  description = "IP privado a ser atribuido a NIC da VM (null caso private_ip_allocation seja Dynamic)."
  type        = string
  default     = null
}

variable "vm_size" {
  description = "Tamanho da VM a ser criada."
  type        = string
  default     = "Standard_B2s"
}

variable "admin_username" {
  description = "Nome do usuario administrador da VM."
  type        = string
  default     = "azureuser"

  validation {
    condition     = length(trimspace(var.admin_username)) > 0 && !contains(["root", "admin", "administrator"], lower(trimspace(var.admin_username)))
    error_message = "Informe um admin_username valido e diferente dos nomes reservados pelo Azure (root, admin, administrator)."
  }
}

variable "admin_password" {
  description = "Senha do usuario administrador da VM."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.admin_password) >= 12 && can(regex("[A-Z]", var.admin_password)) && can(regex("[a-z]", var.admin_password)) && can(regex("[0-9]", var.admin_password)) && can(regex("[^A-Za-z0-9]", var.admin_password))
    error_message = "A senha deve ter pelo menos 12 caracteres, incluindo letras maiusculas, minusculas, numeros e caracteres especiais."
  }
}

variable "os_disk_storage_account_type" {
  description = "Tipo de disco do sistema operacional."
  type        = string
  default     = "Standard_LRS"

  validation {
    condition     = contains(["Standard_LRS", "StandardSSD_LRS", "Premium_LRS", "StandardSSD_ZRS", "Premium_ZRS"], var.os_disk_storage_account_type)
    error_message = "Tipo de disco invalido. Use Standard_LRS, StandardSSD_LRS, Premium_LRS, StandardSSD_ZRS ou Premium_ZRS."
  }
}

variable "os_disk_caching" {
  description = "Tipo de cache do disco do sistema operacional da VM."
  type        = string
  default     = "ReadWrite"

  validation {
    condition     = contains(["None", "ReadOnly", "ReadWrite"], var.os_disk_caching)
    error_message = "Tipo de cache invalido. Use None, ReadOnly ou ReadWrite."
  }
}

variable "source_image_reference" {
  description = "Referencia da imagem do sistema operacional a ser usada na VM."
  type = object({
    publisher = string
    offer     = string
    sku       = string
    version   = string
  })
  default = {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
}


variable "tags" {
  description = "Mapa de tags padrao aplicadas a VM e recursos associados."
  type        = map(string)
  default     = {}
}