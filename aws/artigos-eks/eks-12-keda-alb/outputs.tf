output "cluster_name" {
  description = "Nome do cluster EKS"
  value       = module.eks.name
}

output "kubernetes_version" {
  description = "Versão do Kubernetes do control plane"
  value       = module.eks.kubernetes_version
}

output "vpc_id" {
  description = "ID da VPC do cluster (a mesma passada ao LB controller)"
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "Subnets públicas (tag kubernetes.io/role/elb), onde nasce o ALB internet-facing"
  value       = module.vpc.public_subnet_ids
}

output "karpenter_node_role_name" {
  description = "Role dos nós do Karpenter; vai no spec.role do EC2NodeClass"
  value       = module.karpenter.node_role_name
}

output "lb_controller_role_arn" {
  description = "Role do AWS Load Balancer Controller (Pod Identity)"
  value       = module.lb_controller.role_arn
}

output "lb_controller_chart_version" {
  description = "Versão do chart do AWS Load Balancer Controller"
  value       = module.lb_controller.chart_version
}

output "keda_operator_role_arn" {
  description = "Role do operator do KEDA (Pod Identity, só leitura do CloudWatch)"
  value       = module.keda.operator_role_arn
}

output "keda_chart_version" {
  description = "Versão do chart do KEDA"
  value       = module.keda.chart_version
}

output "kubeconfig_command" {
  description = "Comando para configurar o kubectl"
  value       = "aws eks update-kubeconfig --region ${var.region} --name ${module.eks.name}"
}
