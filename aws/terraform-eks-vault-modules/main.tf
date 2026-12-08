# HashiCorp Vault em HA no próprio EKS: chart oficial hashicorp/vault, storage
# Raft integrado (cada réplica com seu volume EBS) e auto-unseal com AWS KMS.
#
# A permissão no KMS chega ao pod pelo EKS Pod Identity: a role é associada à
# service account do Vault e o SDK da AWS dentro do Vault acha as credenciais
# sozinho (AWS_CONTAINER_CREDENTIALS_FULL_URI), sem chave de acesso no seal.

locals {
  service_account = "vault"

  kms_policy_json = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "VaultAutoUnseal"
      Effect   = "Allow"
      Action   = ["kms:Encrypt", "kms:Decrypt", "kms:DescribeKey"]
      Resource = var.kms_key_arn
    }]
  })

  # Configuração do servidor (HCL). Cada réplica tenta entrar no cluster Raft
  # pelas outras (retry_join), então só a vault-0 precisa do "operator init".
  retry_join = join("\n", [for i in range(var.replicas) : <<-EOT
    retry_join {
      leader_api_addr = "http://vault-${i}.vault-internal:8200"
    }
  EOT
  ])

  server_config = <<-EOT
    ui = ${var.ui_enabled}

    listener "tcp" {
      address         = "[::]:8200"
      cluster_address = "[::]:8201"
      tls_disable     = 1
    }

    storage "raft" {
      path = "/vault/data"
      ${indent(2, local.retry_join)}
    }

    seal "awskms" {
      region     = "${var.region}"
      kms_key_id = "${var.kms_key_arn}"
    }

    service_registration "kubernetes" {}
  EOT
}

module "pod_identity" {
  source = "../terraform-eks-pod-identity-modules"

  cluster_name = var.cluster_name
  role_name    = "Vault-${var.cluster_name}"
  service_accounts = [
    { namespace = var.namespace, name = local.service_account },
  ]
  inline_policy_json = local.kms_policy_json
  tags               = var.tags
}

resource "helm_release" "this" {
  name             = "vault"
  repository       = "https://helm.releases.hashicorp.com"
  chart            = "vault"
  version          = var.chart_version
  namespace        = var.namespace
  create_namespace = true

  # Os pods só ficam Ready depois do "vault operator init" (feito fora do
  # Terraform, uma única vez). Esperar aqui travaria o apply.
  wait = false

  values = [yamlencode({
    global = { enabled = true }

    # Os segredos chegam aos pods pelo Vault Secrets Operator; o injector
    # (sidecar) fica desligado.
    injector = { enabled = false }

    server = {
      image = var.image_tag == null ? {} : { tag = var.image_tag }

      serviceAccount = { create = true, name = local.service_account }
      nodeSelector   = var.node_selector

      dataStorage = {
        enabled      = true
        size         = var.storage_size
        storageClass = var.storage_class
      }

      ha = {
        enabled  = true
        replicas = var.replicas
        raft = {
          enabled   = true
          setNodeId = true
          config    = local.server_config
        }
      }
    }

    ui = { enabled = var.ui_enabled }
  })]

  # A associação do Pod Identity precisa existir antes de o pod nascer.
  depends_on = [module.pod_identity]
}
