
variable "secret_names" {
  description = "Names of application secrets"
  type        = set(string)
}

variable "environment" {
  description = "Environment name (dev, qa, prod)"
  type        = string
}