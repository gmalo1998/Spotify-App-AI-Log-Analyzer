
# -----------------------------------------
# EKS Cluster Name
# -----------------------------------------

variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string

  validation {
    condition     = length(var.cluster_name) > 0
    error_message = "Cluster name cannot be empty."
  }
}

# -----------------------------------------
# Kubernetes Version
# -----------------------------------------

variable "cluster_version" {
  description = "Kubernetes version for EKS"
  type        = string
}

# -----------------------------------------
# Private Subnet IDs
# -----------------------------------------

variable "subnet_ids" {
  description = "Private subnet IDs for EKS cluster and nodes"
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 2
    error_message = "EKS requires at least two subnet IDs for this configuration."
  }
}

# -----------------------------------------
# Node Group Configuration
# -----------------------------------------

variable "node_instance_types" {
  description = "EC2 instance types for EKS worker nodes"
  type        = list(string)

  validation {
    condition     = length(var.node_instance_types) > 0
    error_message = "At least one EC2 instance type must be provided."
  }
}

variable "node_desired_size" {
  description = "Desired number of worker nodes"
  type        = number

  validation {
    condition     = var.node_desired_size >= 1
    error_message = "Desired node count must be at least 1."
  }
}

variable "node_min_size" {
  description = "Minimum number of worker nodes"
  type        = number

  validation {
    condition     = var.node_min_size >= 1
    error_message = "Minimum node count must be at least 1."
  }
}

variable "node_max_size" {
  description = "Maximum number of worker nodes"
  type        = number

  validation {
    condition = (
      var.node_max_size >= var.node_min_size &&
      var.node_desired_size >= var.node_min_size &&
      var.node_desired_size <= var.node_max_size
    )
    error_message = "Node scaling must satisfy min_size <= desired_size <= max_size."
  }
}

# -----------------------------------------
# EKS Public Endpoint Access
# -----------------------------------------

variable "cluster_endpoint_public_access_cidrs" {
  description = "Allowed CIDR blocks for public EKS API access"
  type        = list(string)

  validation {
    condition = (
      length(var.cluster_endpoint_public_access_cidrs) > 0 &&
      alltrue([
        for cidr in var.cluster_endpoint_public_access_cidrs :
        can(cidrnetmask(cidr))
      ])
    )
    error_message = "Provide at least one valid IPv4 CIDR block for EKS public endpoint access."
  }
}
