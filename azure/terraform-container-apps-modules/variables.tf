variable "name" {
  description = "Nome do Container App"
  type        = string
}

variable "environment_name" {
  description = "Nome do Container App Environment"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group onde os recursos serão criados"
  type        = string
}

variable "location" {
  description = "Região Azure"
  type        = string
}

variable "log_analytics_workspace_id" {
  description = "ID do Log Analytics Workspace que recebe os logs do environment (ver terraform-log-analytics-modules)"
  type        = string
}

variable "container_name" {
  type = string
}

variable "image" {
  description = "Imagem do container (ex: mcr.microsoft.com/azuredocs/containerapps-helloworld:latest)"
  type        = string
}

variable "cpu" {
  type    = number
  default = 0.25
}

variable "memory" {
  type    = string
  default = "0.5Gi"
}

variable "min_replicas" {
  description = "0 permite scale-to-zero (sem custo quando ocioso)"
  type        = number
  default     = 0
}

variable "max_replicas" {
  type    = number
  default = 2
}

variable "environment_variables" {
  description = "Variáveis de ambiente do container"
  type        = map(string)
  default     = {}
}

variable "enable_ingress" {
  type    = bool
  default = true
}

variable "ingress_external" {
  description = "true expõe publicamente, false só dentro do Container App Environment"
  type        = bool
  default     = true
}

variable "ingress_target_port" {
  type    = number
  default = 80
}

variable "tags" {
  description = "Tags aplicadas aos recursos"
  type        = map(string)
  default     = {}
}
