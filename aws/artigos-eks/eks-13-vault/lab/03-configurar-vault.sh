#!/usr/bin/env bash
# Configura o Vault: auth kubernetes, database secrets engine e a política da
# aplicação. Tudo roda dentro da vault-0 com o root token do init.
set -euo pipefail
cd "$(dirname "$0")/.."
NS=vault
HOST=$(terraform output -raw rds_address)
ROOT=$(jq -r .root_token lab/init.json)
VAULT_DB_PASS=$(cat lab/vault_admin.pass)

v() { kubectl -n "$NS" exec -i vault-0 -- env VAULT_TOKEN="$ROOT" vault "$@"; }

# 1) Auth kubernetes: o Vault roda no cluster, então valida os tokens das
#    service accounts com a própria SA dele (TokenReview, authDelegator do chart).
v auth enable kubernetes
v write auth/kubernetes/config kubernetes_host="https://kubernetes.default.svc:443"

# 2) Database secrets engine apontando para o RDS com o usuário vault_admin.
#    sslmode=require: o RDS PostgreSQL 15+ exige TLS (rds.force_ssl=1).
#    scram-sha-256: a senha não trafega em texto para o banco.
v secrets enable database
v write database/config/app-db \
  plugin_name=postgresql-database-plugin \
  connection_url="postgresql://{{username}}:{{password}}@${HOST}:5432/app?sslmode=require" \
  username=vault_admin password="$VAULT_DB_PASS" \
  password_authentication=scram-sha-256 \
  allowed_roles=app

# Depois disso, só o Vault conhece a senha do vault_admin.
v write -f database/rotate-root/app-db
rm -f lab/vault_admin.pass

# 3) Role "app": cada credencial é um usuário novo com SELECT em pedidos.
#    TTLs curtos para ver a troca acontecer no laboratório.
#    revocation_statements desfaz só o que o creation_statements concedeu. Sem
#    ele, o plugin roda um REVOKE ALL em todas as tabelas e sequences do schema
#    e falha ("permission denied for sequence") quando o usuário do Vault não é
#    dono de tudo: os usuários vencidos ficam no banco (sem conseguir logar,
#    graças ao VALID UNTIL, mas acumulando).
v write database/roles/app \
  db_name=app-db \
  creation_statements="CREATE ROLE \"{{name}}\" WITH LOGIN PASSWORD '{{password}}' VALID UNTIL '{{expiration}}'; GRANT USAGE ON SCHEMA public TO \"{{name}}\"; GRANT SELECT ON pedidos TO \"{{name}}\";" \
  revocation_statements="REVOKE SELECT ON pedidos FROM \"{{name}}\"; REVOKE USAGE ON SCHEMA public FROM \"{{name}}\"; DROP ROLE IF EXISTS \"{{name}}\";" \
  default_ttl=2m max_ttl=6m

# 4) Política e role do kubernetes auth para a service account app/app.
v policy write app-db - <<'HCL'
path "database/creds/app" {
  capabilities = ["read"]
}
HCL

v write auth/kubernetes/role/app \
  bound_service_account_names=app \
  bound_service_account_namespaces=app \
  audience=vault \
  token_policies=app-db \
  token_ttl=1h

v read database/creds/app   # teste: um usuário v-root-app-... com lease de 2m
