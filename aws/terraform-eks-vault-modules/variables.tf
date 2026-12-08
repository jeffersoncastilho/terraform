variable "cluster_name" {
  description = "Nome do cluster EKS (também nomeia a role do Vault)"
  type        = string
}

variable "region" {
  description = "Região da chave KMS"
  type        = string
}

variable "kms_key_arn" {
  description = "ARN da chave KMS do auto-unseal"
  type        = string
}

variable "chart_version" {
  description = "Versão do chart hashicorp/vault"
  type        = string
}

variable "image_tag" {
  description = "Tag da imagem do Vault; null = a appVersion do chart"
  type        = string
  default     = null
}

variable "namespace" {
  description = "Namespace do Vault"
  type        = string
  default     = "vault"
}

variable "replicas" {
  description = "Réplicas do Vault (Raft precisa de número ímpar: 3 tolera a perda de uma)"
  type        = number
  default     = 3
}

variable "storage_class" {
  description = "StorageClass dos volumes do Raft"
  type        = string
}

variable "storage_size" {
  description = "Tamanho do volume de cada réplica"
  type        = string
  default     = "10Gi"
}

variable "node_selector" {
  description = "nodeSelector dos pods do Vault"
  type        = map(string)
  default     = {}
}

variable "ui_enabled" {
  description = "Liga a interface web do Vault"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags dos recursos da AWS"
  type        = map(string)
  default     = {}
}
