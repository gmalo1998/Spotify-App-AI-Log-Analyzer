resource "aws_s3_bucket" "mys3bucket" {
  bucket = "gmalo-qa-terraform-ci-s3testbucket-2026"
  tags = {
    Name        = "qa-terraform-ci-s3testbucket"
    Environment = "qa"
  }
}

######******#############