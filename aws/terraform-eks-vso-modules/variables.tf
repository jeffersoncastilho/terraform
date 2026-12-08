variable "chart_version" {
  description = "Versão do chart hashicorp/vault-secrets-operator"
  type        = string
}

variable "vault_address" {
  description = "Endereço do Vault visto de dentro do cluster (ex.: http://vault-active.vault.svc:8200)"
  type        = string
}

variable "namespace" {
  description = "Namespace do operator"
  type        = string
  default     = "vault-secrets-operator"
}

variable "node_selector" {
  description = "nodeSelector do operator"
  type        = map(string)
  default     = {}
}

variable "client_cache_persistence" {
  description = "Persistência do cache de clientes: none, direct-unencrypted ou direct-encrypted (este exige Transit no Vault)"
  type        = string
  default     = "direct-unencrypted"
}
