variable "name" {
  description = "Nome da instância API Management (globalmente único)"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group onde a instância será criada"
  type        = string
}

variable "location" {
  description = "Região Azure da instância"
  type        = string
}

variable "publisher_name" {
  type = string
}

variable "publisher_email" {
  type = string
}

variable "sku_name" {
  description = "Ex: Consumption_0 (provisiona em ~15min, cobra por chamada), Developer_1, Standard_1"
  type        = string
  default     = "Consumption_0"
}

variable "apis" {
  description = "APIs publicadas, cada uma com suas operations e uma policy XML opcional"
  type = list(object({
    name         = string
    revision     = string
    display_name = string
    path         = string
    protocols    = list(string)
    service_url  = string
    xml_policy   = optional(string)
    operations = optional(list(object({
      operation_id = string
      display_name = string
      method       = string
      url_template = string
    })), [])
  }))
  default = []
}

variable "tags" {
  description = "Tags aplicadas à instância"
  type        = map(string)
  default     = {}
}
