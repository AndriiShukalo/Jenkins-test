terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.74.0"
    }
  }
}


provider "aws" {
  region = "eu-central-1"
}

terraform {

  backend "s3" {
    bucket  = "tfstate-bucket-softserve"
    key     = "terraform.tfstate"
    region  = "eu-central-1"
    encrypt = true
  }
}

module "vpc" {
  source = "terraform-aws-modules/vpc/aws"

  name = "jenkins-vpc"
  cidr = "10.0.0.0/16"

  azs                = ["eu-central-1a"]
  private_subnets    = ["10.0.1.0/24"]
  public_subnets     = ["10.0.101.0/24"]
  putin_khuylo       = true
  enable_nat_gateway = true
  # enable_vpn_gateway = true

  tags = {
    application = "JenkinsCD"
    Environment = "dev"
  }
}



data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

}

resource "aws_iam_role" "ssm-access" {
  name = "ssm-access"

  # Terraform's "jsonencode" function converts a
  # Terraform expression result to valid JSON syntax.
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      },
    ]
  })

  tags = {
    tag-key = "ssm"
  }
}

resource "aws_iam_role_policy_attachment" "ssm_access" {
  role       = aws_iam_role.ssm-access.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "ec2-instance-profile"
  role = aws_iam_role.ssm-access.name
}

module "ec2_instance" {
  source = "terraform-aws-modules/ec2-instance/aws"

  name                        = "ec2-Jenkins"
  ami                         = data.aws_ami.ubuntu.image_id
  associate_public_ip_address = true
  instance_type               = "t3.micro"
  #key_name                    = "jenkins"
  monitoring           = true
  subnet_id            = module.vpc.public_subnets[0]
  iam_instance_profile = aws_iam_instance_profile.ec2_profile.name
  security_group_ingress_rules = {
    jenkins = {
      from_port   = 8080
      ip_protocol = "tcp"
      cidr_ipv4   = "0.0.0.0/0"
      description = "SSH from internal"
    }
  }
  tags = {
    application = "JenkinsCD"
    Terraform   = "true"
    Environment = "dev"
  }

  putin_khuylo = true
}

#   egress_rules = {
#     all = {
#       ip_protocol = "-1"
#       cidr_ipv4   = "0.0.0.0/0"
#     }
#   }

#   tags = {
#     Environment = "dev"
#   }
# }

# resource "aws_iam_role" "ssh_role" {
#   name = "ssh_role"

#   # Terraform's "jsonencode" function converts a
#   # Terraform expression result to valid JSON syntax.
#   assume_role_policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [
#       {
#         Action = "sts:AssumeRole"
#         Effect = "Allow"
#         Sid    = ""
#         Principal = {
#           Service = "ec2.amazonaws.com"
#         }
#       },
#     ]
#   })

#   tags = {
#     tag-key = "tag-value"
#   }
# }
