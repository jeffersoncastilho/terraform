# KEDA escalando uma aplicação HTTP pelas requisições do ALB.
# Série artigos-eks | Artigo: eks-12-keda-alb
#
# Mesmo cluster do eks-11 (node group "system" fixo + Karpenter para os nós da
# aplicação), trocando a fila SQS por tráfego HTTP:
# - AWS Load Balancer Controller (eks-06) cria o ALB a partir do Ingress, com
#   target-type ip (cada pod é um alvo do target group);
# - o ALB publica no CloudWatch a métrica RequestCountPerTarget (namespace
#   AWS/ApplicationELB), uma vez por minuto;
# - o KEDA lê essa métrica com o scaler aws-cloudwatch, usando a role do
#   operator via Pod Identity (só cloudwatch:GetMetricData e afins);
# - os pods sem lugar fazem o Karpenter criar nós Spot/On-Demand.
# Ingress, app, TriggerAuthentication e ScaledObject ficam em k8s/ (kubectl).

module "vpc" {
  source = "../../terraform-vpc-modules"

  name               = "vpc-${var.cluster_name}"
  cidr_block         = var.vpc_cidr
  az_count           = 2
  single_nat_gateway = true

  # As subnets já saem com kubernetes.io/role/elb (públicas) e
  # kubernetes.io/role/internal-elb (privadas), que o LB controller usa para
  # escolher onde criar o ALB. Aqui só entra a tag de descoberta do Karpenter.
  private_subnet_tags = {
    "karpenter.sh/discovery" = var.cluster_name
  }
}

module "eks" {
  source = "../../terraform-eks-modules"

  name               = var.cluster_name
  kubernetes_version = var.kubernetes_version
  subnet_ids         = module.vpc.private_subnet_ids

  public_access_cidrs = var.public_access_cidrs
}

resource "aws_ec2_tag" "cluster_sg_discovery" {
  resource_id = module.eks.cluster_security_group_id
  key         = "karpenter.sh/discovery"
  value       = var.cluster_name
}

module "ng_system" {
  source = "../../terraform-eks-node-group-modules"

  cluster_name   = module.eks.name
  name           = "system"
  subnet_ids     = module.vpc.private_subnet_ids
  instance_types = ["t3.medium"]

  min_size     = 2
  desired_size = 2
  max_size     = 2

  labels = { "node-role" = "system" }
}

module "addons" {
  source = "../../terraform-eks-addon-modules"

  cluster_name       = module.eks.name
  kubernetes_version = module.eks.kubernetes_version

  addons = {
    vpc-cni                = {}
    coredns                = {}
    kube-proxy             = {}
    eks-pod-identity-agent = {}
  }

  depends_on = [module.ng_system]
}

module "karpenter" {
  source = "../../terraform-eks-karpenter-modules"

  cluster_name  = module.eks.name
  chart_version = var.karpenter_chart_version

  # Depois do LB controller: o webhook dele (mservice.elbv2.k8s.aws) intercepta
  # todo Service criado no cluster. Instalados em paralelo, o chart do Karpenter
  # cria o Service antes de o webhook ter pods prontos e o helm falha com
  # "no endpoints available for service aws-load-balancer-webhook-service".
  depends_on = [module.addons, module.lb_controller]
}

# ── Entrada HTTP ──────────────────────────────────────────────────────────────

# O controller fica nos nós fixos: se ele caísse num nó do Karpenter, a
# consolidação poderia tirá-lo do ar justamente quando o tráfego cai.
module "lb_controller" {
  source = "../../terraform-eks-lb-controller-modules"

  cluster_name  = module.eks.name
  region        = var.region
  vpc_id        = module.vpc.vpc_id
  chart_version = var.lb_controller_chart_version
  node_selector = { "node-role" = "system" }

  depends_on = [module.addons]
}

# ── KEDA ──────────────────────────────────────────────────────────────────────

# Sem fila: a role do operator só lê métricas do CloudWatch.
module "keda" {
  source = "../../terraform-eks-keda-modules"

  cluster_name    = module.eks.name
  chart_version   = var.keda_chart_version
  cloudwatch_read = true
  node_selector   = { "node-role" = "system" }

  # mesmo motivo do Karpenter: os Services do KEDA passam pelo webhook do LB controller
  depends_on = [module.addons, module.lb_controller]
}
