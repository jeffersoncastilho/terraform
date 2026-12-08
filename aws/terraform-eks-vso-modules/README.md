# terraform-eks-vso-modules (AWS)

Vault Secrets Operator (VSO) no EKS em um módulo: chart oficial `hashicorp/vault-secrets-operator` com `helm_release`, `VaultConnection` padrão apontando para o Vault e `nodeSelector` do operator.

O VSO sincroniza segredos do Vault em `Secret`s do Kubernetes. Com `VaultDynamicSecret` ele renova o lease de credenciais dinâmicas (ex.: usuário de banco com TTL) e, quando a credencial muda, reinicia os workloads listados em `rolloutRestartTargets`. `VaultAuth` e os `Vault*Secret` ficam em YAML aplicado com `kubectl`.

`client_cache_persistence = "direct-encrypted"` é o mais seguro, mas exige o secrets engine Transit e um `VaultAuth` para o próprio operator; o padrão `direct-unencrypted` guarda o cache num Secret do namespace do operator.

## Uso

```hcl
module "vso" {
  source = "../../terraform-eks-vso-modules"

  chart_version = "1.6.2"
  vault_address = module.vault.address
  node_selector = { "node-role" = "system" }
}
```

## Inputs

| Nome | Descrição | Padrão |
|---|---|---|
| `chart_version` | Versão do chart | — |
| `vault_address` | Endereço do Vault dentro do cluster | — |
| `namespace` | Namespace do operator | `vault-secrets-operator` |
| `node_selector` | nodeSelector | `{}` |
| `client_cache_persistence` | `none`, `direct-unencrypted` ou `direct-encrypted` | `direct-unencrypted` |

## Outputs

`namespace`, `chart_version`.
