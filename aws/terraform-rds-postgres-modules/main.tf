# Amazon RDS for PostgreSQL em subnets privadas, sem acesso público.
# A entrada na porta 5432 só é liberada para os security groups informados
# (ex.: o security group do cluster EKS, onde rodam os pods).
#
# A senha do usuário master nasce aleatória e fica no state. Quando o Vault
# assume o banco (database secrets engine + rotate-root), essa senha deixa de
# valer: só o Vault passa a conhecê-la.

resource "random_password" "master" {
  length           = 32
  special          = true
  override_special = "!#$%^&*()-_=+[]{}<>:?" # sem / @ " e espaço, que o RDS não aceita
}

resource "aws_db_subnet_group" "this" {
  name       = var.identifier
  subnet_ids = var.subnet_ids
  tags       = var.tags
}

resource "aws_security_group" "this" {
  name = "${var.identifier}-rds"
  # A AWS só aceita ASCII na descrição de security group (sem acento).
  description = "PostgreSQL ${var.identifier} - entrada apenas dos security groups autorizados"
  vpc_id      = var.vpc_id
  tags        = merge(var.tags, { Name = "${var.identifier}-rds" })
}

# Chave = posição na lista (conhecida já no plan); o ID do security group
# pode ser "known after apply" quando nasce no mesmo apply (ex.: o do EKS).
resource "aws_vpc_security_group_ingress_rule" "postgres" {
  for_each = { for i, id in var.allowed_security_group_ids : tostring(i) => id }

  security_group_id            = aws_security_group.this.id
  referenced_security_group_id = each.value
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
  description                  = "PostgreSQL a partir do security group autorizado ${each.key}"
}

resource "aws_db_instance" "this" {
  identifier     = var.identifier
  engine         = "postgres"
  engine_version = var.engine_version
  instance_class = var.instance_class

  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  storage_type          = "gp3"
  storage_encrypted     = true

  db_name  = var.db_name
  username = var.master_username
  password = random_password.master.result

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.this.id]
  publicly_accessible    = false
  multi_az               = var.multi_az

  backup_retention_period = var.backup_retention_period
  skip_final_snapshot     = var.skip_final_snapshot
  deletion_protection     = var.deletion_protection
  apply_immediately       = true

  # O RDS (PostgreSQL 15+) já vem com rds.force_ssl = 1: toda conexão
  # precisa de TLS (no cliente, sslmode=require ou mais forte).

  tags = var.tags
}
