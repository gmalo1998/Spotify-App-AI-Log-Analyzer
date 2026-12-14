

# =====================================================
# EKS CLUSTER NAME
# =====================================================

variable "cluster_name" {
  description = "Existing EKS cluster name"
  type        = string
}

# =====================================================
# EKS CLUSTER ARN
# =====================================================

variable "cluster_arn" {
  description = "ARN of the existing EKS cluster"
  type        = string
}

# =====================================================
# PROJECT NAME
# =====================================================

variable "project_name" {
  description = "Project name used for resource naming and tags"
  type        = string
  default     = "spotify"
}

# =====================================================
# ENVIRONMENT
# =====================================================

variable "environment" {
  description = "Environment owning the controller"
  type        = string
  default     = "shared"
}

# =====================================================
# KUBERNETES NAMESPACE
# =====================================================

variable "namespace" {
  description = "Namespace for AWS Load Balancer Controller"
  type        = string
  default     = "kube-system"
}

# =====================================================
# KUBERNETES SERVICE ACCOUNT
# =====================================================

variable "service_account" {
  description = "Service account used by AWS Load Balancer Controller"
  type        = string
  default     = "aws-load-balancer-controller"
}
