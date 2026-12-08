variable "region" {
  description = "Região AWS"
  type        = string
  default     = "us-east-1"
}

variable "cluster_name" {
  description = "Nome do cluster EKS"
  type        = string
  default     = "eks-blog-castilho"
}

variable "kubernetes_version" {
  description = "Versão do Kubernetes (VSO 1.6 testado até 1.37; EKS 1.36 em standard support até 08/2027)"
  type        = string
  default     = "1.36"
}

variable "vpc_cidr" {
  description = "CIDR da VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_access_cidrs" {
  description = "CIDRs autorizados no endpoint público da API (use o IP da sua rede /32)"
  type        = list(string)
}

variable "vault_chart_version" {
  description = "Versão do chart hashicorp/vault"
  type        = string
  default     = "0.34.1"
}

variable "vault_image_tag" {
  description = "Imagem do Vault (o chart 0.34.1 traz 2.0.4; o 2.2 usa o AWS SDK v2 no seal awskms)"
  type        = string
  default     = "2.2.2"
}

variable "vso_chart_version" {
  description = "Versão do chart hashicorp/vault-secrets-operator"
  type        = string
  default     = "1.6.2"
}

variable "postgres_version" {
  description = "Versão do RDS for PostgreSQL"
  type        = string
  default     = "18.6"
}

variable "tags" {
  description = "Tags padrão de todos os recursos"
  type        = map(string)
  default = {
    project    = "blog-castilho-eks"
    managed_by = "terraform"
  }
}
