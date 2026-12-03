# Azure Container Apps: roda um container com scale-to-zero, ingress HTTPS
# gerenciado e billing por uso — sem gerenciar Kubernetes, sem VM.
# Série: artigos-paas | Artigo: paas-02-container-apps
#
# Refatorado para consumir módulos reutilizáveis em vez de recursos crus:
# terraform-resource-group-modules, terraform-log-analytics-modules e o
# novo terraform-container-apps-modules.
#
# Aplicado, testado e destruído em 2026-09-03, antes da refatoração para
# módulos: o curl no FQDN público retornou HTTP 200 com a app de exemplo.
# Depois da refatoração, reconfirmado com terraform validate/plan (sem
# reaplicar). Custo baixo (consumo por vCPU-segundo, escala a zero quando
# ociosa).

module "rg" {
  source = "../../terraform-resource-group-modules"

  resource_type = "rg"
  project_name  = "blog-castilho-containerapps"
  environment   = "prod"
  location      = var.location

  tags = var.tags
}

module "log_analytics" {
  source = "../../terraform-log-analytics-modules"

  name                = "log-containerapps-blog-castilho"
  resource_group_name = module.rg.name
  location            = var.location
  retention_in_days   = 30

  tags = var.tags
}

# Imagem de exemplo oficial da Microsoft (usada na própria documentação do
# Container Apps) — responde numa página HTML simples de "hello world".
module "container_app" {
  source = "../../terraform-container-apps-modules"

  name                       = "ca-blog-castilho"
  environment_name           = "cae-blog-castilho"
  resource_group_name        = module.rg.name
  location                   = var.location
  log_analytics_workspace_id = module.log_analytics.workspace_id

  container_name = "hello-world"
  image          = "mcr.microsoft.com/azuredocs/containerapps-helloworld:latest"
  cpu            = 0.25
  memory         = "0.5Gi"
  min_replicas   = 0
  max_replicas   = 2

  enable_ingress      = true
  ingress_external    = true
  ingress_target_port = 80

  tags = var.tags
}
