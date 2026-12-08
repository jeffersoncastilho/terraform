# terraform-kms-modules (AWS)

Chave KMS simétrica com alias, rotação automática anual e janela de exclusão configurável.

A key policy só delega para o IAM da própria conta (`root`). Quem usa a chave recebe as ações (`kms:Encrypt`, `kms:Decrypt`, `kms:DescribeKey`…) na política IAM da role, com `Resource` restrito ao `key_arn` deste módulo.

## Uso

```hcl
module "kms_vault" {
  source = "../../terraform-kms-modules"

  alias       = "vault-unseal-eks-blog-castilho"
  description = "Auto-unseal do Vault"
}
```

## Inputs

| Nome | Descrição | Padrão |
|---|---|---|
| `alias` | Alias sem o prefixo `alias/` | — |
| `description` | Descrição da chave | `Chave gerenciada pelo Terraform` |
| `enable_key_rotation` | Rotação anual automática | `true` |
| `deletion_window_in_days` | Janela de exclusão (7–30 dias) | `7` |
| `tags` | Tags | `{}` |

## Outputs

`key_id`, `key_arn`, `alias_name`.
