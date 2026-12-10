# terraform-api-management-modules

Módulo Terraform para uma instância Azure API Management com APIs, operations e uma policy XML opcional por API.

## Uso

```hcl
module "apim" {
  source              = "../terraform-api-management-modules"
  name                = "apim-meulab"
  resource_group_name = module.rg.name
  location             = "eastus"
  publisher_name        = "Meu Time"
  publisher_email       = "time@exemplo.com"
  sku_name              = "Consumption_0"

  apis = [{
    name         = "httpbin-api"
    revision     = "1"
    display_name = "HTTPBin (exemplo)"
    path         = "httpbin"
    protocols    = ["https"]
    service_url  = "https://httpbin.org"

    operations = [{
      operation_id = "get-ip"
      display_name = "Get IP"
      method       = "GET"
      url_template = "/ip"
    }]

    xml_policy = <<XML
<policies>
  <inbound><base /></inbound>
  <backend><base /></backend>
  <outbound>
    <base />
    <set-header name="X-Gateway" exists-action="override"><value>apim-meulab</value></set-header>
  </outbound>
  <on-error><base /></on-error>
</policies>
XML
  }]

  tags = { managed_by = "terraform" }
}
```

## Inputs

| Nome | Tipo | Obrigatório | Descrição |
|------|------|-------------|-----------|
| `name` | `string` | sim | Nome da instância (globalmente único) |
| `resource_group_name` | `string` | sim | Resource Group da instância |
| `location` | `string` | sim | Região Azure |
| `publisher_name` / `publisher_email` | `string` | sim | Dados do publisher |
| `sku_name` | `string` | não | Padrão `Consumption_0` |
| `apis` | `list(object)` | não | APIs, cada uma com `operations` e `xml_policy` opcionais |
| `tags` | `map(string)` | não | Tags aplicadas à instância |

## Outputs

| Nome | Descrição |
|------|-----------|
| `id` | ID da instância |
| `gateway_url` | URL do gateway |
| `api_ids` | Map nome => ID das APIs |

## Requisitos

| Nome | Versão |
|------|--------|
| Terraform | >= 1.5 |
| azurerm | ~> 4.0 |
