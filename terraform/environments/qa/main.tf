resource "aws_s3_bucket" "mys3bucket" {
  bucket = "gmalo-qa-tf-ci-test-2026-ganesh-78921"
  tags = {
    Name        = "qa-terraform-ci-s3testbucket"
    Environment = "qa"
  }
}

######******#############