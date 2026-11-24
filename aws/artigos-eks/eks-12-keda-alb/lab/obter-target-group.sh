#!/usr/bin/env bash
# Descobre a dimensão TargetGroup (targetgroup/<nome>/<id>, o final do ARN) e o
# endereço do ALB criados pelo controller para o Ingress web/web.
# O controller registra o target group num TargetGroupBinding do namespace;
# dele sai o ARN sem precisar procurar por tag na AWS.
# Uso: eval "$(./obter-target-group.sh)"   → exporta TARGET_GROUP e ALB_URL
set -euo pipefail
NS="${NS:-web}"
TG_ARN=$(kubectl get targetgroupbindings -n "$NS" -o jsonpath='{.items[0].spec.targetGroupARN}')
if [ -z "$TG_ARN" ]; then
  echo "nenhum TargetGroupBinding em $NS: o ALB ainda não foi criado (kubectl describe ingress -n $NS web)" >&2
  exit 1
fi
HOST=$(kubectl get ingress web -n "$NS" -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
echo "export TARGET_GROUP=${TG_ARN##*:}"
echo "export ALB_URL=http://${HOST}/"
