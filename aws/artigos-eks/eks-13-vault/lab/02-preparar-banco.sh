#!/usr/bin/env bash
# Cria no RDS o usuário que o Vault vai administrar (vault_admin) e a tabela
# de exemplo. Roda num pod temporário, porque o RDS é privado.
# O master só é usado aqui; a partir daí quem cria usuários é o Vault.
set -euo pipefail
cd "$(dirname "$0")/.."

HOST=$(terraform output -raw rds_address)
MASTER=$(terraform output -raw rds_master_username)
export PGPASSWORD_MASTER=$(terraform output -raw rds_master_password)
VAULT_DB_PASS=$(openssl rand -base64 24 | tr -d '/+=')
echo -n "$VAULT_DB_PASS" > lab/vault_admin.pass && chmod 600 lab/vault_admin.pass

kubectl create namespace app --dry-run=client -o yaml | kubectl apply -f -
kubectl -n app create configmap db --from-literal=host="$HOST" --dry-run=client -o yaml | kubectl apply -f -

kubectl -n app run psql-setup --rm -i --restart=Never \
  --image=public.ecr.aws/docker/library/postgres:18-alpine \
  --env=PGHOST="$HOST" --env=PGUSER="$MASTER" --env=PGDATABASE=app \
  --env=PGPASSWORD="$PGPASSWORD_MASTER" --env=PGSSLMODE=require \
  -- psql -v ON_ERROR_STOP=1 <<SQL
CREATE TABLE IF NOT EXISTS pedidos (id serial PRIMARY KEY, cliente text, total numeric(10,2));
INSERT INTO pedidos (cliente, total) VALUES ('ana', 120.50), ('bruno', 89.90), ('carla', 310.00);

-- Usuário do Vault: cria roles (CREATEROLE) e repassa só SELECT em pedidos.
CREATE ROLE vault_admin WITH LOGIN CREATEROLE PASSWORD '${VAULT_DB_PASS}';
GRANT CONNECT ON DATABASE app TO vault_admin;
GRANT USAGE ON SCHEMA public TO vault_admin WITH GRANT OPTION;
GRANT SELECT ON pedidos TO vault_admin WITH GRANT OPTION;
SQL
