output "environment_id" {
  value = azurerm_container_app_environment.this.id
}

output "id" {
  value = azurerm_container_app.this.id
}

output "fqdn" {
  value = try(azurerm_container_app.this.ingress[0].fqdn, null)
}
