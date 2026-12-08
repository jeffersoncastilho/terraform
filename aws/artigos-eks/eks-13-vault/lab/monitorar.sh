#!/usr/bin/env bash
# Linha do tempo das credenciais: a cada 20 s, qual usuário está no Secret
# db-creds, quantas credenciais diferentes já apareceram, pods prontos e
# quantos usuários dinâmicos existem no banco naquele momento.
# Uso: lab/monitorar.sh [duração em s] > lab/linha-do-tempo.csv  (log em lab/usuarios.log)
set -uo pipefail
cd "$(dirname "$0")"
DUR=${1:-1500}; T0=$(date +%s); vistos=""; n=0
echo "segundos,credenciais_emitidas,pods_prontos,usuarios_no_banco"
while :; do
  t=$(( $(date +%s) - T0 )); [ "$t" -gt "$DUR" ] && break
  u=$(kubectl -n app get secret db-creds -o jsonpath='{.data.username}' 2>/dev/null | base64 -d 2>/dev/null)
  if [ -n "$u" ] && ! grep -qx "$u" <<<"$vistos"; then vistos="$vistos"$'\n'"$u"; n=$((n+1)); echo "$t $u" >> usuarios.log; fi
  p=$(kubectl -n app get deploy pedidos -o jsonpath='{.status.readyReplicas}' 2>/dev/null); p=${p:-0}
  pod=$(kubectl -n app get pods -l app=pedidos --field-selector=status.phase=Running -o name 2>/dev/null | head -1)
  r=$( [ -n "$pod" ] && kubectl -n app exec "$pod" -- psql -At -c "select count(*) from pg_roles where rolname like 'v-%'" 2>/dev/null || echo "")
  echo "$t,$n,$p,${r:-}"
  sleep 20
done
