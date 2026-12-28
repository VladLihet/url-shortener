provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project   = "url-shortener"
      ManagedBy = "terraform"
    }
  }
}

data "aws_caller_identity" "current" {}
