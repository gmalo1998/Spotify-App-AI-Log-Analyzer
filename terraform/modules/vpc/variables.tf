
# -----------------------------------------
# Environment
# -----------------------------------------

variable "environment" {
  description = "Environment name"
  type        = string

  validation {
    condition     = contains(["shared"], var.environment)
    error_message = "Environment must be shared."
  }
}

# -----------------------------------------
# VPC CIDR
# -----------------------------------------

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "Provide a valid IPv4 CIDR block for the VPC."
  }
}

# -----------------------------------------
# Availability Zones
# -----------------------------------------

variable "availability_zones" {
  description = "Availability zones for the VPC"
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) >= 2
    error_message = "At least two availability zones are required."
  }
}

# -----------------------------------------
# Public Subnet CIDRs
# -----------------------------------------

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_cidrs) == length(var.availability_zones)
    error_message = "Public subnet count must match availability zone count."
  }

  validation {
    condition = alltrue([
      for cidr in var.public_subnet_cidrs : can(cidrnetmask(cidr))
    ])
    error_message = "All public subnet CIDRs must be valid IPv4 CIDR blocks."
  }
}

# -----------------------------------------
# Private Subnet CIDRs
# -----------------------------------------

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets"
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_cidrs) == length(var.availability_zones)
    error_message = "Private subnet count must match availability zone count."
  }

  validation {
    condition = alltrue([
      for cidr in var.private_subnet_cidrs : can(cidrnetmask(cidr))
    ])
    error_message = "All private subnet CIDRs must be valid IPv4 CIDR blocks."
  }
}

# -----------------------------------------
# EKS Cluster Name
# -----------------------------------------

variable "cluster_name" {
  description = "EKS cluster name for subnet discovery tags"
  type        = string
}
