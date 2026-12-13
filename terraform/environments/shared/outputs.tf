
# -----------------------------------------
# ECR Outputs
# -----------------------------------------

output "ecr_repository_urls" {
  description = "URLs of shared ECR repositories"
  value       = module.ecr.repository_urls
}

# -----------------------------------------
# VPC Outputs
# -----------------------------------------

output "vpc_id" {
  description = "Shared VPC ID"
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs for EKS"
  value       = module.vpc.private_subnet_ids
}

# -----------------------------------------
# EKS Outputs
# -----------------------------------------

output "eks_cluster_name" {
  description = "Shared EKS cluster name"
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "Shared EKS cluster endpoint"
  value       = module.eks.cluster_endpoint
}

output "eks_cluster_version" {
  description = "Shared EKS Kubernetes version"
  value       = module.eks.cluster_version
}

output "eks_node_group_name" {
  description = "EKS managed node group name"
  value       = module.eks.node_group_name
}

output "eks_cluster_role_arn" {
  description = "EKS cluster IAM role ARN"
  value       = module.eks.cluster_role_arn
}

output "eks_node_group_role_arn" {
  description = "EKS node group IAM role ARN"
  value       = module.eks.node_group_role_arn
}
