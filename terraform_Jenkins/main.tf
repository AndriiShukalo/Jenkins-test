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
    bucket  = "devops-team2-jenkinstfstate"
    key     = "terraform.tfstate"
    region  = "eu-north-1"
    encrypt = true
  }
}

resource "aws_s3_bucket" "tfstate_bucket" {

  bucket = "devops-team2-jenkinstfstate"

  tags = {
    Name        = "tfstate-bucket-jenkins"
    Environment = "Dev"
  }

  lifecycle {
    prevent_destroy = true
  }
}

# Bucket for Ansible ability to transfer files via SSM
resource "aws_s3_bucket" "transfer_bucket" {

  bucket = var.transfer_bucket_name

  tags = var.infrastructure_tags

}

# VPC for Jenkins
module "vpc" {
  source = "terraform-aws-modules/vpc/aws"

  name = var.vpc_name
  cidr = var.vpc_cidr

  azs                = var.vpc_azs
  private_subnets    = var.vpc_private_subnets
  public_subnets     = var.vpc_public_subnets
  putin_khuylo       = true
  enable_nat_gateway = true

  tags = var.infrastructure_tags
}

module "iam_role_ec2" {
  source    = "./modules/iam"
  role_name = "ec2-jenkins-role"
  policy_arns = [
    "arn:aws:iam::aws:policy/AmazonS3FullAccess",
    "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  ]

  tags = var.infrastructure_tags
}

# EC2 instance for Jenkins
module "ec2_instance" {
  source = "terraform-aws-modules/ec2-instance/aws"

  name                         = var.ec2_name
  ami                          = var.ami_id
  associate_public_ip_address  = true
  instance_type                = var.instance_type
  monitoring                   = true
  subnet_id                    = module.vpc.public_subnets[0]
  iam_instance_profile         = module.iam_role_ec2.instance_profile_name
  security_group_ingress_rules = var.security_group_ingress_rules

  root_block_device = [
    {
      volume_size           = 20
      volume_type           = "gp3"
      delete_on_termination = true
    }
  ]

  tags = var.infrastructure_tags

  putin_khuylo = true
}