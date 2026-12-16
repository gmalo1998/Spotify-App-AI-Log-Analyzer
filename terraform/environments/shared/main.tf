
# -----------------------------------------
# ECR Module
# -----------------------------------------

module "ecr" {
  source = "../../modules/ecr"

  repository_names = var.repository_names
}

# -----------------------------------------
# VPC Module
# -----------------------------------------

module "vpc" {
  source = "../../modules/vpc"

  environment        = "shared"
  vpc_cidr           = "10.10.0.0/16"
  availability_zones = ["us-east-1a", "us-east-1b"]

  public_subnet_cidrs = [
    "10.10.1.0/24",
    "10.10.2.0/24"
  ]

  private_subnet_cidrs = [
    "10.10.11.0/24",
    "10.10.12.0/24"
  ]

  cluster_name = "spotify-eks"
}

# -----------------------------------------
# EKS Module
# -----------------------------------------

module "eks" {
  source = "../../modules/eks"

  cluster_name    = "spotify-eks"
  cluster_version = "1.37"

  subnet_ids = module.vpc.private_subnet_ids

  cluster_endpoint_public_access_cidrs = ["0.0.0.0/0"]

  node_instance_types = ["t3.medium"]

  node_desired_size = 2
  node_min_size     = 2
  node_max_size     = 3
}

# -----------------------------------------
# AWS Load Balancer Controller IAM Module
# -----------------------------------------

module "alb" {
  source = "../../modules/alb"

  cluster_name    = module.eks.cluster_name
  cluster_arn     = module.eks.cluster_arn
  project_name    = "spotify"
  environment     = "shared"
  namespace       = "kube-system"
  service_account = "aws-load-balancer-controller"
}



# -----------------------------------------
# AWS Load Balancer Controller - Helm
# -----------------------------------------

resource "helm_release" "aws_load_balancer_controller" {
  name       = "aws-load-balancer-controller"
  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  version    = "3.8.0"

  namespace        = "kube-system"
  create_namespace = false

  values = [
    file("${path.module}/../../../helm-charts/aws-load-balancer-controller/values.yaml")
  ]

  wait    = true
  timeout = 600

  depends_on = [
    module.alb
  ]
}


#----------------------------------
# Monitoring tool 
#----------------------------------

module "monitoring" {
  source = "../../modules/monitoring"
}
