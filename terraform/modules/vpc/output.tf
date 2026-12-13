
# -----------------------------------------
# VPC Outputs
# -----------------------------------------

output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.main.cidr_block
}

# -----------------------------------------
# Internet Gateway Output
# -----------------------------------------

output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = aws_internet_gateway.main.id
}

# -----------------------------------------
# Public Subnet Outputs
# -----------------------------------------

output "public_subnet_ids" {
  description = "IDs of public subnets"
  value       = aws_subnet.public[*].id
}

# -----------------------------------------
# Private Subnet Outputs
# -----------------------------------------

output "private_subnet_ids" {
  description = "IDs of private subnets"
  value       = aws_subnet.private[*].id
}

# -----------------------------------------
# NAT Gateway Outputs
# -----------------------------------------

output "nat_gateway_ids" {
  description = "IDs of NAT Gateways"
  value       = aws_nat_gateway.main[*].id
}

# -----------------------------------------
# Availability Zone Outputs
# -----------------------------------------

output "availability_zones" {
  description = "Availability zones used by the VPC"
  value       = var.availability_zones
}
