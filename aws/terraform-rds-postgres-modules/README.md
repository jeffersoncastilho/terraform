# terraform-rds-postgres-modules (AWS)

Amazon RDS for PostgreSQL privado, em um módulo:

- subnet group nas subnets informadas e `publicly_accessible = false`;
- security group próprio, com a porta 5432 aberta só para os security groups em `allowed_security_group_ids`;
- disco gp3 criptografado, backup automático e `deletion_protection` ligado por padrão;
- senha do master aleatória (`random_password`), exposta como output `sensitive`.

No PostgreSQL 15 ou mais novo o RDS já exige TLS (`rds.force_ssl = 1`): conecte com `sslmode=require` ou mais forte.

Se o banco for entregue a um gerenciador de credenciais (ex.: database secrets engine do Vault com `rotate-root`), a senha do output deixa de valer depois da rotação.

## Uso

```hcl
module "rds" {
  source = "../../terraform-rds-postgres-modules"

  identifier                 = "app-db"
  engine_version             = "18.6"
  vpc_id                     = module.vpc.vpc_id
  subnet_ids                 = module.vpc.private_subnet_ids
  allowed_security_group_ids = [module.eks.cluster_security_group_id]
}
```

Exige os providers `aws` e `random`.

## Inputs

| Nome | Descrição | Padrão |
|---|---|---|
| `identifier` | Nome da instância | — |
| `vpc_id` | VPC | — |
| `subnet_ids` | Subnets privadas (2+ AZs) | — |
| `allowed_security_group_ids` | SGs liberados na 5432 | `[]` |
| `engine_version` | Versão do PostgreSQL | — |
| `instance_class` | Classe | `db.t4g.micro` |
| `allocated_storage` / `max_allocated_storage` | Disco (GiB) | `20` / `0` |
| `db_name` | Banco inicial | `app` |
| `master_username` | Usuário master | `dbadmin` |
| `multi_az` | Multi-AZ | `false` |
| `backup_retention_period` | Dias de backup | `1` |
| `skip_final_snapshot` | Destroy sem snapshot | `false` |
| `deletion_protection` | Bloqueia destroy | `true` |
| `tags` | Tags | `{}` |

## Outputs

`address`, `port`, `db_name`, `master_username`, `master_password` (sensitive), `security_group_id`.
