#!/usr/bin/env bash
# Linha do tempo do teste: requisições por alvo × réplicas × pods pendentes ×
# nós do Karpenter. requisicoes_por_alvo é o último ponto de RequestCountPerTarget
# (Sum de 60 s) no CloudWatch, o mesmo valor que o KEDA lê, com o mesmo atraso.
# Uso: TARGET_GROUP=targetgroup/... AWS_REGION=us-east-1 ./monitorar.sh > linha-do-tempo.csv
set -uo pipefail
INICIO=$(date +%s)
desde() { date -u -v-"$1"M +%Y-%m-%dT%H:%M:%SZ 2>/dev/null || date -u -d "$1 minutes ago" +%Y-%m-%dT%H:%M:%SZ; }
echo "segundos,requisicoes_por_alvo,replicas_desejadas,pods_running,pods_pending,nos_karpenter"
while true; do
  RPT=$(aws cloudwatch get-metric-statistics --region "$AWS_REGION" \
    --namespace AWS/ApplicationELB --metric-name RequestCountPerTarget \
    --dimensions Name=TargetGroup,Value="$TARGET_GROUP" \
    --start-time "$(desde 5)" --end-time "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
    --period 60 --statistics Sum \
    --query 'sort_by(Datapoints,&Timestamp)[-1].Sum' --output text 2>/dev/null)
  [ "$RPT" = "None" ] || [ -z "$RPT" ] && RPT=0
  DESEJADAS=$(kubectl get deploy web -n web -o jsonpath='{.spec.replicas}' 2>/dev/null)
  RUNNING=$(kubectl get pods -n web -l app=web --field-selector=status.phase=Running --no-headers 2>/dev/null | wc -l | tr -d ' ')
  PENDING=$(kubectl get pods -n web -l app=web --field-selector=status.phase=Pending --no-headers 2>/dev/null | wc -l | tr -d ' ')
  NOS=$(kubectl get nodes -l karpenter.sh/nodepool=default --no-headers 2>/dev/null | wc -l | tr -d ' ')
  echo "$(( $(date +%s) - INICIO )),${RPT%.*},${DESEJADAS:-0},${RUNNING},${PENDING},${NOS}"
  sleep 10
done
