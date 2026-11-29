resource "aws_s3_bucket" "mys3bucket" {
  bucket = "gmalo-dev-terraform-ci-test-2026"
  tags = {
    Name        = "dev-terraform-ci-test"
    Environment = "dev"
  }
}