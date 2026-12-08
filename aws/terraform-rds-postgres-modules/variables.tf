variable "identifier" {
  description = "Nome da instância (também nomeia subnet group e security group)"
  type        = string
}

variable "vpc_id" {
  description = "VPC da instância"
  type        = string
}

variable "subnet_ids" {
  description = "Subnets privadas (pelo menos duas AZs)"
  type        = list(string)
}

variable "allowed_security_group_ids" {
  description = "Security groups que podem conectar na porta 5432"
  type        = list(string)
  default     = []
}

variable "engine_version" {
  description = "Versão do PostgreSQL (aws rds describe-db-engine-versions --engine postgres)"
  type        = string
}

variable "instance_class" {
  description = "Classe da instância"
  type        = string
  default     = "db.t4g.micro"
}

variable "allocated_storage" {
  description = "Disco inicial (GiB)"
  type        = number
  default     = 20
}

variable "max_allocated_storage" {
  description = "Limite do autoscaling de disco (GiB); 0 desliga"
  type        = number
  default     = 0
}

variable "db_name" {
  description = "Banco criado junto com a instância"
  type        = string
  default     = "app"
}

variable "master_username" {
  description = "Usuário master"
  type        = string
  default     = "dbadmin"
}

variable "multi_az" {
  description = "Réplica síncrona em outra AZ"
  type        = bool
  default     = false
}

variable "backup_retention_period" {
  description = "Dias de backup automático (0 desliga)"
  type        = number
  default     = 1
}

variable "skip_final_snapshot" {
  description = "true = destroy sem snapshot final (laboratório)"
  type        = bool
  default     = false
}

variable "deletion_protection" {
  description = "Bloqueia o destroy da instância"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags dos recursos"
  type        = map(string)
  default     = {}
}
