variable "aws_region" {
  description = "Name of AWS region"
  type        = string
  default     = "eu-north-1"
}

variable "tfstate_bucket_name" {
  description = "Name of the Terraform state bucket"
  type        = string
  default     = "tfstate-bucket-softserve"
}