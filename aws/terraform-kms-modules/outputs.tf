output "key_id" {
  description = "ID da chave"
  value       = aws_kms_key.this.key_id
}

output "key_arn" {
  description = "ARN da chave (use nas políticas IAM de quem consome)"
  value       = aws_kms_key.this.arn
}

output "alias_name" {
  description = "Alias completo (alias/...)"
  value       = aws_kms_alias.this.name
}
