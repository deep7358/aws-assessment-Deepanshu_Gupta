// Variables for EC2 + Nginx static site

variable "region" {
  description = "AWS region to deploy the EC2 instance"
  type        = string
  default     = "ap-south-1"
}

variable "name_prefix" {
  description = "Prefix used for naming and tagging AWS resources (e.g. Deepanshu_Gupta)"
  type        = string
  default     = "Deepanshu_Gupta"
}

variable "public_subnet_id" {
  description = "ID of the public subnet where the EC2 instance will run"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC where security groups will be created"
  type        = string
}

variable "my_ip_cidr" {
  description = "Your IP address in CIDR notation for SSH access (e.g. 1.2.3.4/32)"
  type        = string
}

variable "public_key_path" {
  description = "Path to your existing SSH public key file (e.g. ~/.ssh/id_rsa.pub)"
  type        = string
}


