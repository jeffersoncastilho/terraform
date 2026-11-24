#!/usr/bin/env bash
# Gera tráfego HTTP no ALB em degraus "requisições_por_segundo:duração".
# Depende do hey (https://github.com/rakyll/hey): brew install hey
# O hey limita a taxa por conexão (-q), então a taxa total vira
# CONEXOES × (RPS ÷ CONEXOES). Com 600 req/min por pod no ScaledObject,
# 150 req/s = 9.000 req/min ≈ 15 pods.
# Uso: ALB_URL=http://... ./gerar-carga.sh 50:3m 150:8m 50:3m
set -euo pipefail
: "${ALB_URL:?exporte ALB_URL (eval \"\$(./obter-target-group.sh)\")}"
CONEXOES="${CONEXOES:-30}"
DEGRAUS=("$@")
[ ${#DEGRAUS[@]} -eq 0 ] && DEGRAUS=("50:3m" "150:8m" "50:3m")
for degrau in "${DEGRAUS[@]}"; do
  RPS="${degrau%%:*}"
  DURACAO="${degrau##*:}"
  POR_CONEXAO=$(( (RPS + CONEXOES - 1) / CONEXOES ))
  echo "$(date +%T) degrau: ${RPS} req/s por ${DURACAO} (${CONEXOES} conexões × ${POR_CONEXAO} req/s)" >&2
  # só o resumo de cada degrau: taxa obtida e distribuição de status HTTP
  hey -z "$DURACAO" -c "$CONEXOES" -q "$POR_CONEXAO" "$ALB_URL" \
    | grep -E 'Requests/sec|Status code|\[[0-9]{3}\]' >&2 || true
done
echo "$(date +%T) fim da carga" >&2
