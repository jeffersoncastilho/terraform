output "address" {
  description = "Endereço DNS da instância"
  value       = aws_db_instance.this.address
}

output "port" {
  description = "Porta do PostgreSQL"
  value       = aws_db_instance.this.port
}

output "db_name" {
  description = "Banco criado"
  value       = aws_db_instance.this.db_name
}

output "master_username" {
  description = "Usuário master"
  value       = aws_db_instance.this.username
}

output "master_password" {
  description = "Senha inicial do master (deixa de valer depois do rotate-root do Vault)"
  value       = random_password.master.result
  sensitive   = true
}

output "security_group_id" {
  description = "Security group da instância"
  value       = aws_security_group.this.id
}
