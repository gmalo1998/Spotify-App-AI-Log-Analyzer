resource "aws_s3_bucket" "mys3bucket" {
  bucket = "gmalo-dev-tf-ci-test-2026-ganesh-78921"
  tags = {
    Name        = "dev-terraform-ci-s3testbucket"
    Environment = "dev"
  }
}