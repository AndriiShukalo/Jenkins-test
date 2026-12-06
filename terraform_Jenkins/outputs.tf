output "vpc_id" {
  description = "The ID of the VPC"
  value       = module.vpc.vpc_id
}

output "ec2_instance_id" {
  description = "The ID of the EC2 instance"
  value       = module.ec2_instance.id
}
output "ec2_instance_ip" {
  description = "public_ip_of_ec2"
  value       = module.ec2_instance.public_ip
}

output "s3_ansible_bucket" {
  description = "bucket for transfer files via ssm"
  value       =  aws_s3_bucket.transfer_bucket.bucket
}

output "aws_region" {
  description = "aws region"
  value       =  var.aws_region
}