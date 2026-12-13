variable "secret_names" {
  description = "Names of application secrets for each environment"
  type        = set(string)
}