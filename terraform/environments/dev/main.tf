resource "aws_s3_bucket" "mys3bucket" {
  bucket = "gmalo-dev-terraform-ci-s3testbucket-2026"
  tags = {
    Name        = "dev-terraform-ci-s3testbucket"
    Environment = "dev"
  }
}