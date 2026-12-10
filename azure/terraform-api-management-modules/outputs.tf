output "id" {
  value = azurerm_api_management.this.id
}

output "gateway_url" {
  value = azurerm_api_management.this.gateway_url
}

output "api_ids" {
  value = { for k, v in azurerm_api_management_api.this : k => v.id }
}
