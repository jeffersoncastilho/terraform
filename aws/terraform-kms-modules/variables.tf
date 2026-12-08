variable "alias" {
  description = "Alias da chave, sem o prefixo alias/"
  type        = string
}

variable "description" {
  description = "Descrição da chave"
  type        = string
  default     = "Chave gerenciada pelo Terraform"
}

variable "enable_key_rotation" {
  description = "Rotação automática anual do material da chave"
  type        = bool
  default     = true
}

variable "deletion_window_in_days" {
  description = "Dias entre o destroy e a exclusão definitiva (7 a 30); durante a janela a chave pode ser recuperada"
  type        = number
  default     = 7
}

variable "tags" {
  description = "Tags da chave"
  type        = map(string)
  default     = {}
}
