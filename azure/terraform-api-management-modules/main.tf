resource "azurerm_api_management" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  publisher_name      = var.publisher_name
  publisher_email     = var.publisher_email
  sku_name            = var.sku_name
  tags                = var.tags
}

resource "azurerm_api_management_api" "this" {
  for_each = { for a in var.apis : a.name => a }

  name                = each.value.name
  resource_group_name = var.resource_group_name
  api_management_name = azurerm_api_management.this.name
  revision            = each.value.revision
  display_name        = each.value.display_name
  path                = each.value.path
  protocols           = each.value.protocols
  service_url         = each.value.service_url
}

locals {
  operations = flatten([
    for a in var.apis : [
      for o in a.operations : merge(o, { api_name = a.name, key = "${a.name}/${o.operation_id}" })
    ]
  ])
}

resource "azurerm_api_management_api_operation" "this" {
  for_each = { for o in local.operations : o.key => o }

  operation_id        = each.value.operation_id
  api_name            = azurerm_api_management_api.this[each.value.api_name].name
  api_management_name = azurerm_api_management.this.name
  resource_group_name = var.resource_group_name
  display_name        = each.value.display_name
  method              = each.value.method
  url_template        = each.value.url_template
}

resource "azurerm_api_management_api_policy" "this" {
  for_each = { for a in var.apis : a.name => a if a.xml_policy != null }

  api_name            = azurerm_api_management_api.this[each.key].name
  api_management_name = azurerm_api_management.this.name
  resource_group_name = var.resource_group_name
  xml_content         = each.value.xml_policy
}
