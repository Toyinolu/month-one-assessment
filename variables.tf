variable "aws_region" {
  description = "AWS region to deploy resources in"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefix used in resource name tags"
  type        = string
  default     = "techcorp"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets (one per AZ)"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets (one per AZ)"
  type        = list(string)
  default     = ["10.0.3.0/24", "10.0.4.0/24"]
}

variable "bastion_instance_type" {
  description = "EC2 instance type for the bastion host"
  type        = string
  default     = "t3.micro"
}

variable "web_instance_type" {
  description = "EC2 instance type for the web servers"
  type        = string
  default     = "t3.micro"
}

variable "db_instance_type" {
  description = "EC2 instance type for the database server"
  type        = string
  default     = "t3.small"
}

variable "key_pair_name" {
  description = "Name to assign to the EC2 key pair created by Terraform"
  type        = string
  default     = "techcorp-key"
}

variable "public_key_path" {
  description = "Path to the public SSH key file used for EC2 access"
  type        = string
  default     = "./techcorp-key.pub"
}

variable "my_ip_cidr" {
  description = "Your public IP in CIDR notation, allowed for SSH to the bastion"
  type        = string
}

variable "ssh_password" {
  description = "Password for ec2-user (used for SSH from bastion to web/db when password auth is enabled)"
  type        = string
  sensitive   = true
}

variable "db_name" {
  description = "Initial PostgreSQL database name"
  type        = string
  default     = "techcorp"
}

variable "db_username" {
  description = "PostgreSQL admin username"
  type        = string
  default     = "techadmin"
}

variable "db_password" {
  description = "PostgreSQL admin password"
  type        = string
  sensitive   = true
}
