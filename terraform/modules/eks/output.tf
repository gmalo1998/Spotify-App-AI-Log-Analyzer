
# -----------------------------------------
# EKS Cluster Outputs
# -----------------------------------------

output "cluster_name" {
  description = "Name of the EKS cluster"
  value       = aws_eks_cluster.main.name
}

output "cluster_endpoint" {
  description = "Endpoint of the EKS cluster"
  value       = aws_eks_cluster.main.endpoint
}

output "cluster_certificate_authority_data" {
  description = "Certificate authority data for EKS"
  value       = aws_eks_cluster.main.certificate_authority[0].data
  sensitive   = true
}

output "cluster_version" {
  description = "Kubernetes version of the EKS cluster"
  value       = aws_eks_cluster.main.version
}

# -----------------------------------------
# Node Group Outputs
# -----------------------------------------

output "node_group_name" {
  description = "Name of the managed node group"
  value       = aws_eks_node_group.main.node_group_name
}

# -----------------------------------------
# IAM Role Outputs
# -----------------------------------------

output "cluster_role_arn" {
  description = "IAM role ARN used by EKS cluster"
  value       = aws_iam_role.cluster.arn
}

output "node_group_role_arn" {
  description = "IAM role ARN used by EKS worker nodes"
  value       = aws_iam_role.node_group.arn
}

# -----------------------------------------
# EKS Cluster ARN
# -----------------------------------------

output "cluster_arn" {
  description = "ARN of the EKS cluster"
  value       = aws_eks_cluster.main.arn
}