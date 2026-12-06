variable "aws_region" {
  description = "Name of AWS region"
  type        = string
  default     = "eu-north-1"
}


variable "tfstate_bucket_name" {
  description = "Name of the Terraform state bucket"
  type        = string
  default     = "tfstate-bucket-jenkins"
}

variable "transfer_bucket_name" {
  description = "Name of the S3 bucket for Ansible file transfer via SSM"
  type        = string
  default     = "ssm-ansible-bucket-tgb"
}
variable "infrastructure_tags" {
  description = "Map of tags to assign to the infrastructure resources"
  type        = map(string)
  default = {
    Environment = "Default"
    Project     = "Jenkins"
  }
}


#VPC variables
variable "vpc_name" {
  description = "Name of the VPC"
  type        = string
  default     = "jenkins-vpc"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "vpc_private_subnets" {
  description = "List of private subnets for the VPC"
  type        = list(string)
  default     = ["10.0.1.0/24"]
}

variable "vpc_public_subnets" {
  description = "List of public subnets for the VPC"
  type        = list(string)
  default     = ["10.0.101.0/24"]
}
variable "vpc_azs" {
  description = "List of availability zones for the VPC"
  type        = list(string)
  default     = ["eu-north-1a"]
}


#EC2 instance variables
variable "ami_id" {
  description = "ID of the AMI to use for the EC2 instance"
  type        = string
  default     = "ami-0ee29c8db378dfd53"
}
variable "instance_type" {
  description = "Type of EC2 instance"
  type        = string
  default     = "t3.micro"
}

variable "ec2_name" {
  description = "Name of the EC2 instance"
  type        = string
  default     = "ec2-jenkins"
}

variable "security_group_ingress_rules" {
  type = map(object({
    from_port   = number
    ip_protocol = string
    cidr_ipv4   = string
    description = string
  }))
  default = {
    jenkins = {
      from_port   = 8080
      ip_protocol = "tcp"
      cidr_ipv4   = "0.0.0.0/0"
      description = "Jenkins port"
    }
  }
}