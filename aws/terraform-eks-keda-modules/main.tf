# KEDA no EKS: chart oficial (https://kedacore.github.io/charts) e, opcional,
# role do operator via EKS Pod Identity para os scalers da AWS (SQS e CloudWatch).
#
# Com podIdentity.provider = aws e sem roleArn na TriggerAuthentication, o
# KEDA usa a cadeia padrão de credenciais do AWS SDK, que já entende o EKS
# Pod Identity. Por isso a permissão fica na role do operator: ele é quem lê
# a fila ou a métrica, não o pod da aplicação.

# Cada scaler da AWS ganha só o que lê:
# - aws-sqs-queue: atributos da fila (mensagens visíveis e em processamento);
# - aws-cloudwatch: GetMetricData, que não aceita restrição por recurso (por
#   isso Resource "*"). GetMetricStatistics e ListMetrics não são usados pelo
#   scaler, mas ajudam a depurar com a mesma role (aws cloudwatch ...).
# jsonencode (e não um data source) porque o count do módulo de Pod Identity
# precisa saber já no plan que a política existe.
locals {
  sqs_statements = length(var.sqs_queue_arns) > 0 ? [{
    Sid      = "ReadQueueDepth"
    Effect   = "Allow"
    Action   = ["sqs:GetQueueAttributes", "sqs:GetQueueUrl"]
    Resource = var.sqs_queue_arns
  }] : []

  cloudwatch_statements = var.cloudwatch_read ? [{
    Sid    = "ReadCloudWatchMetrics"
    Effect = "Allow"
    Action = [
      "cloudwatch:GetMetricData",
      "cloudwatch:GetMetricStatistics",
      "cloudwatch:ListMetrics",
    ]
    Resource = "*"
  }] : []

  operator_statements = concat(local.sqs_statements, local.cloudwatch_statements)
  create_role         = length(var.sqs_queue_arns) > 0 || var.cloudwatch_read

  operator_policy_json = jsonencode({
    Version   = "2012-10-17"
    Statement = local.operator_statements
  })
}

module "pod_identity" {
  source = "../terraform-eks-pod-identity-modules"
  count  = local.create_role ? 1 : 0

  cluster_name = var.cluster_name
  role_name    = "KedaOperator-${var.cluster_name}"
  service_accounts = [
    { namespace = var.namespace, name = "keda-operator" },
  ]
  inline_policy_json = local.operator_policy_json
  tags               = var.tags
}

resource "helm_release" "this" {
  name             = "keda"
  repository       = "https://kedacore.github.io/charts"
  chart            = "keda"
  version          = var.chart_version
  namespace        = var.namespace
  create_namespace = true

  # O nodeSelector global vale para operator, metrics server e webhooks:
  # o KEDA fica nos nós fixos, longe dos nós que ele mesmo faz o Karpenter criar.
  values = [yamlencode({
    nodeSelector = var.node_selector
    operator     = { replicaCount = var.operator_replicas }
  })]

  # A associação do Pod Identity precisa existir antes de o pod do operator
  # nascer: as credenciais são injetadas na criação do pod.
  depends_on = [module.pod_identity]
}
