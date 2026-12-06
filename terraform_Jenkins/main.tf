terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.74.0"
    }
  }
}


provider "aws" {
  region = "eu-north-1"
}

terraform {

  backend "s3" {
    bucket  = "devops-team2-tfstate"
    key     = "terraform.tfstate"
    region  = "eu-north-1"
    encrypt = true
  }
}

resource "aws_s3_bucket" "tfstate_bucket" {

  bucket = var.tfstate_bucket_name

  tags = {
    Name        = "tfstate-bucket-jenkins"
    Environment = "Dev"
  }

  lifecycle {
    prevent_destroy = true
  }

}
