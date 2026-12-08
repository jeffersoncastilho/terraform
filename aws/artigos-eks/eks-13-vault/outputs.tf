output "cluster_name" {
  description = "Nome do cluster EKS"
  value       = module.eks.name
}

output "kubeconfig_command" {
  description = "Comando para configurar o kubectl"
  value       = "aws eks update-kubeconfig --region ${var.region} --name ${module.eks.name}"
}

output "vault_address" {
  description = "Endereço do Vault dentro do cluster"
  value       = module.vault.address
}

output "vault_role_arn" {
  description = "Role do Vault (Pod Identity, só a chave do unseal)"
  value       = module.vault.role_arn
}

output "kms_key_arn" {
  description = "Chave KMS do auto-unseal"
  value       = module.kms_vault.key_arn
}

output "rds_address" {
  description = "Endpoint do PostgreSQL"
  value       = module.rds.address
}

output "rds_master_username" {
  description = "Usuário master (só para criar o usuário do Vault)"
  value       = module.rds.master_username
}

output "rds_master_password" {
  description = "Senha do master (terraform output -raw rds_master_password)"
  value       = module.rds.master_password
  sensitive   = true
}
