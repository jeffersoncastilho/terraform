# API Management, tier Consumption: publica uma API interna (ou de terceiros)
# atrás de um gateway com throttling, chave de API e transformação de
# requisição/resposta, sem precisar manter servidor de gateway próprio.
# Série: artigos-paas | Artigo: paas-03-api-management
#
# Consome módulos reutilizáveis em vez de recursos crus:
# terraform-resource-group-modules e o novo terraform-api-management-modules.
#
# Aplicado, testado e destruído em 2026-09-08: a chamada sem chave voltou 401
# (toda API nasce com subscription_required = true) e, com a subscription
# master, voltou 200 com o cabeçalho X-Gateway injetado pela policy.
# Tier Consumption escolhido de propósito: provisiona em poucos minutos (bem
# mais rápido que Developer/Standard, que levam 30-45 min) e cobra por
# chamada, sem taxa fixa mensal alta.

module "rg" {
  source = "../../terraform-resource-group-modules"

  resource_type = "rg"
  project_name  = "blog-castilho-apim"
  environment   = "prod"
  location      = var.location

  tags = var.tags
}

# API de exemplo publicada apontando pra um backend público conhecido
# (httpbin.org) — só pra demonstrar o gateway funcionando de ponta a ponta
# sem precisar manter um backend próprio. Policy simples adiciona um
# cabeçalho de resposta customizado, só pra provar que o APIM está de fato
# interceptando e transformando o tráfego, não apenas repassando.

module "apim" {
  source = "../../terraform-api-management-modules"

  name                = "apim-blog-castilho"
  resource_group_name = module.rg.name
  location            = var.location
  publisher_name      = var.publisher_name
  publisher_email     = var.publisher_email
  sku_name            = "Consumption_0"

  apis = [
    {
      name         = "httpbin-api"
      revision     = "1"
      display_name = "HTTPBin (exemplo)"
      path         = "httpbin"
      protocols    = ["https"]
      service_url  = "https://httpbin.org"

      operations = [
        {
          operation_id = "get-ip"
          display_name = "Get IP"
          method       = "GET"
          url_template = "/ip"
        },
      ]

      xml_policy = <<XML
<policies>
  <inbound>
    <base />
  </inbound>
  <backend>
    <base />
  </backend>
  <outbound>
    <base />
    <set-header name="X-Gateway" exists-action="override">
      <value>apim-blog-castilho</value>
    </set-header>
  </outbound>
  <on-error>
    <base />
  </on-error>
</policies>
XML
    },
  ]

  tags = var.tags
}
