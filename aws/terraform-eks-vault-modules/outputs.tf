output "namespace" {
  description = "Namespace do Vault"
  value       = helm_release.this.namespace
}

output "chart_version" {
  description = "Versão do chart instalada"
  value       = helm_release.this.version
}

output "address" {
  description = "Endereço do Vault dentro do cluster (Service do pod ativo)"
  value       = "http://vault-active.${helm_release.this.namespace}.svc:8200"
}

output "role_arn" {
  description = "Role do Vault via Pod Identity (só Encrypt/Decrypt/DescribeKey na chave do unseal)"
  value       = module.pod_identity.role_arn
}
