# HashiCorp Vault no EKS: segredo dinâmico de banco entregue pelo Vault
# Secrets Operator. Série artigos-eks | Artigo: eks-13-vault
#
# - Vault em HA (3 réplicas, Raft integrado) nos nós do node group "system",
#   com auto-unseal no AWS KMS e a permissão na chave via EKS Pod Identity;
# - RDS PostgreSQL privado, liberado só para o security group do cluster;
# - Vault Secrets Operator (VSO) gerando um usuário de banco por lease (TTL
#   curto) e reiniciando o Deployment da aplicação quando a credencial troca.
# A configuração dentro do Vault (init, auth kubernetes, database engine) é
# feita uma vez pelos scripts de lab/; VaultAuth, VaultDynamicSecret e a
# aplicação ficam em k8s/ (kubectl).

module "vpc" {
  source = "../../terraform-vpc-modules"

  name               = "vpc-${var.cluster_name}"
  cidr_block         = var.vpc_cidr
  az_count           = 2
  single_nat_gateway = true
}

module "eks" {
  source = "../../terraform-eks-modules"

  name               = var.cluster_name
  kubernetes_version = var.kubernetes_version
  subnet_ids         = module.vpc.private_subnet_ids

  public_access_cidrs = var.public_access_cidrs
}

# Três nós porque o chart do Vault espalha as réplicas com anti-afinidade
# obrigatória (uma por nó). Com dois nós, a terceira réplica ficaria Pending.
module "ng_system" {
  source = "../../terraform-eks-node-group-modules"

  cluster_name   = module.eks.name
  name           = "system"
  subnet_ids     = module.vpc.private_subnet_ids
  instance_types = ["t3.medium"]

  min_size     = 3
  desired_size = 3
  max_size     = 3

  labels = { "node-role" = "system" }
}

# ── Volumes do Raft: EBS CSI com Pod Identity (eks-05) ───────────────────────

# V2 é a política gerenciada atual do driver (a service-role/AmazonEBSCSIDriverPolicy
# virou legado em 2026).
module "pi_ebs_csi" {
  source = "../../terraform-eks-pod-identity-modules"

  cluster_name     = module.eks.name
  role_name        = "${var.cluster_name}-ebs-csi"
  service_accounts = []
  policy_arns      = ["arn:aws:iam::aws:policy/AmazonEBSCSIDriverPolicyV2"]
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
    aws-ebs-csi-driver = {
      pod_identity_role_arn = module.pi_ebs_csi.role_arn
      service_account       = "ebs-csi-controller-sa"
      # O add-on cria a StorageClass gp3 "ebs-csi-default-sc" (padrão do
      # cluster). Desde o EKS 1.30 a gp2 não é mais marcada como padrão.
      configuration_values = jsonencode({
        defaultStorageClass = { enabled = true }
      })
    }
  }

  depends_on = [module.ng_system]
}

# ── Vault ─────────────────────────────────────────────────────────────────────

module "kms_vault" {
  source = "../../terraform-kms-modules"

  alias       = "vault-unseal-${var.cluster_name}"
  description = "Auto-unseal do Vault do cluster ${var.cluster_name}"
}

module "vault" {
  source = "../../terraform-eks-vault-modules"

  cluster_name  = module.eks.name
  region        = var.region
  kms_key_arn   = module.kms_vault.key_arn
  chart_version = var.vault_chart_version
  image_tag     = var.vault_image_tag
  storage_class = "ebs-csi-default-sc"
  node_selector = { "node-role" = "system" }

  depends_on = [module.addons]
}

module "vso" {
  source = "../../terraform-eks-vso-modules"

  chart_version = var.vso_chart_version
  vault_address = module.vault.address
  node_selector = { "node-role" = "system" }

  depends_on = [module.addons]
}

# ── Banco ─────────────────────────────────────────────────────────────────────

# Os pods (VPC CNI) saem com o security group do cluster, o mesmo dos nós do
# managed node group: é ele que entra na regra da porta 5432.
module "rds" {
  source = "../../terraform-rds-postgres-modules"

  identifier                 = "${var.cluster_name}-pg"
  engine_version             = var.postgres_version
  vpc_id                     = module.vpc.vpc_id
  subnet_ids                 = module.vpc.private_subnet_ids
  allowed_security_group_ids = [module.eks.cluster_security_group_id]

  # laboratório: destroy sem snapshot nem proteção
  skip_final_snapshot = true
  deletion_protection = false
}
