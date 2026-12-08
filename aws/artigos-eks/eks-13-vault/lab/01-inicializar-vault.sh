#!/usr/bin/env bash
# Inicializa o cluster Raft uma única vez, na vault-0.
# Com auto-unseal no KMS não existem unseal keys: o init devolve recovery
# keys (para operações como gerar um root token novo) e o root token inicial.
# LAB: 1 recovery key. Em produção, -recovery-shares=5 -recovery-threshold=3,
# guardadas fora do cluster, e o root token revogado depois da configuração.
set -euo pipefail
cd "$(dirname "$0")"
NS=vault

kubectl -n "$NS" wait pod/vault-0 --for=jsonpath='{.status.phase}'=Running --timeout=10m
kubectl -n "$NS" exec vault-0 -- vault status || true   # Initialized false, Sealed true

kubectl -n "$NS" exec vault-0 -- vault operator init \
  -recovery-shares=1 -recovery-threshold=1 -format=json > init.json
chmod 600 init.json
echo "init.json gravado (NÃO commitar)"

# vault-1 e vault-2 entram sozinhas pelo retry_join e se destravam pelo KMS.
sleep 30
ROOT=$(jq -r .root_token init.json)
kubectl -n "$NS" exec vault-0 -- env VAULT_TOKEN="$ROOT" vault operator raft list-peers
kubectl -n "$NS" get pods -l app.kubernetes.io/name=vault
