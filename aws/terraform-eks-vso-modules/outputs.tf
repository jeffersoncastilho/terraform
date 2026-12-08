output "namespace" {
  description = "Namespace do operator"
  value       = helm_release.this.namespace
}

output "chart_version" {
  description = "Versão do chart instalada"
  value       = helm_release.this.version
}
