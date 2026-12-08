# Vault Secrets Operator (VSO): chart oficial hashicorp/vault-secrets-operator.
# O operator lê segredos do Vault e grava em Secrets do Kubernetes, renovando
# leases de segredos dinâmicos e reiniciando os workloads quando a credencial
# muda (rolloutRestartTargets). VaultAuth e Vault*Secret ficam em YAML no
# artigo; aqui entra só a conexão padrão com o Vault.

resource "helm_release" "this" {
  name             = "vault-secrets-operator"
  repository       = "https://helm.releases.hashicorp.com"
  chart            = "vault-secrets-operator"
  version          = var.chart_version
  namespace        = var.namespace
  create_namespace = true

  values = [yamlencode({
    # VaultConnection "default" no namespace do operator: os VaultAuth que não
    # apontam para outra conexão usam este endereço.
    defaultVaultConnection = {
      enabled = true
      address = var.vault_address
    }

    controller = {
      nodeSelector = var.node_selector
      manager = {
        clientCache = {
          # Guarda o token do Vault entre reinícios do operator, para não
          # perder os leases dos segredos dinâmicos.
          persistenceModel = var.client_cache_persistence
        }
      }
    }
  })]
}
