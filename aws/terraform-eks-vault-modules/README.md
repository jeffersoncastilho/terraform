# terraform-eks-vault-modules (AWS)

HashiCorp Vault em alta disponibilidade dentro do Amazon EKS, em um módulo:

- chart oficial `hashicorp/vault` com `helm_release`, `wait = false` (os pods só ficam Ready depois do `vault operator init`);
- HA com **storage Raft integrado**: N réplicas (padrão 3), cada uma com seu volume, `retry_join` automático entre elas e `service_registration "kubernetes"` (o Service `vault-active` sempre aponta para o líder);
- **auto-unseal com AWS KMS** (`seal "awskms"`), com a permissão na chave entregue por **EKS Pod Identity** à service account `vault` (role `Vault-<cluster>` com só `kms:Encrypt`, `kms:Decrypt` e `kms:DescribeKey` na chave informada);
- injector (sidecar) desligado: a entrega de segredos fica com o Vault Secrets Operator (`terraform-eks-vso-modules`).

O listener sobe sem TLS (`tls_disable = 1`), aceitável só dentro do cluster em laboratório. Em produção, configure TLS no listener (certificado do cert-manager, por exemplo) e troque `http` por `https` no `retry_join`.

Não informe `role_arn` no seal: com ele o Vault tenta um AssumeRole e não usa as credenciais do Pod Identity.

A chave KMS vem de fora (ex.: `terraform-kms-modules`). Exige os add-ons `eks-pod-identity-agent` e `aws-ebs-csi-driver` (volumes do Raft) e o provider `helm` configurado.

## Uso

```hcl
module "vault" {
  source = "../../terraform-eks-vault-modules"

  cluster_name  = module.eks.name
  region        = var.region
  kms_key_arn   = module.kms_vault.key_arn
  chart_version = "0.34.1"
  image_tag     = "2.2.2"
  storage_class = "ebs-csi-default-sc"
  node_selector = { "node-role" = "system" }
}
```

## Inputs

| Nome | Descrição | Padrão |
|---|---|---|
| `cluster_name` | Cluster EKS (nomeia a role) | — |
| `region` | Região da chave KMS | — |
| `kms_key_arn` | Chave do auto-unseal | — |
| `chart_version` | Versão do chart | — |
| `image_tag` | Tag da imagem (null = appVersion do chart) | `null` |
| `namespace` | Namespace | `vault` |
| `replicas` | Réplicas do Raft (ímpar) | `3` |
| `storage_class` | StorageClass dos volumes | — |
| `storage_size` | Volume por réplica | `10Gi` |
| `node_selector` | nodeSelector | `{}` |
| `ui_enabled` | Interface web | `true` |
| `tags` | Tags da AWS | `{}` |

## Outputs

`namespace`, `chart_version`, `address` (`http://vault-active.<ns>.svc:8200`), `role_arn`.
