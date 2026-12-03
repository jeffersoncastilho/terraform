# terraform-container-apps-modules

Módulo Terraform para um Container App Environment + um Container App, com scale-to-zero e ingress HTTPS gerenciado opcional.

## Uso

```hcl
module "container_app" {
  source                       = "../terraform-container-apps-modules"
  name                          = "ca-meulab"
  environment_name              = "cae-meulab"
  resource_group_name           = module.rg.name
  location                       = "eastus"
  log_analytics_workspace_id    = module.log_analytics.workspace_id
  container_name                 = "hello-world"
  image                           = "mcr.microsoft.com/azuredocs/containerapps-helloworld:latest"

  tags = { managed_by = "terraform" }
}
```

## Inputs

| Nome | Tipo | Obrigatório | Descrição |
|------|------|-------------|-----------|
| `name` | `string` | sim | Nome do Container App |
| `environment_name` | `string` | sim | Nome do Container App Environment |
| `resource_group_name` | `string` | sim | Resource Group dos recursos |
| `location` | `string` | sim | Região Azure |
| `log_analytics_workspace_id` | `string` | sim | Workspace que recebe os logs |
| `container_name` / `image` | `string` | sim | Container principal |
| `cpu` / `memory` | | não | Padrão `0.25` / `0.5Gi` |
| `min_replicas` / `max_replicas` | `number` | não | Padrão `0` (scale-to-zero) / `2` |
| `environment_variables` | `map(string)` | não | Variáveis de ambiente do container |
| `enable_ingress` | `bool` | não | Padrão `true` |
| `ingress_external` | `bool` | não | Padrão `true` (público) |
| `ingress_target_port` | `number` | não | Padrão `80` |
| `tags` | `map(string)` | não | Tags aplicadas aos recursos |

## Outputs

| Nome | Descrição |
|------|-----------|
| `environment_id` | ID do Container App Environment |
| `id` | ID do Container App |
| `fqdn` | FQDN do ingress (`null` se `enable_ingress = false`) |

## Requisitos

| Nome | Versão |
|------|--------|
| Terraform | >= 1.5 |
| azurerm | ~> 4.0 |
