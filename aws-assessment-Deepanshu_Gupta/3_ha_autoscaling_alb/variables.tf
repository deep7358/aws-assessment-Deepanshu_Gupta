// Variables for ALB + Auto Scaling Group module

variable "region" {
  description = "AWS region to deploy the ALB and Auto Scaling Group"
  type        = string
  default     = "ap-south-1"
}

variable "name_prefix" {
  description = "Prefix used for naming and tagging AWS resources (e.g. Deepanshu_Gupta)"
  type        = string
  default     = "Deepanshu_Gupta"
}

variable "vpc_id" {
  description = "ID of the VPC where ALB and instances will be created"
  type        = string
}

variable "public_subnet_ids" {
  description = "List of public subnet IDs for the Internet-facing ALB"
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs for the Auto Scaling Group instances"
  type        = list(string)
}

variable "public_key_path" {
  description = "Path to your existing SSH public key file (e.g. ~/.ssh/id_rsa.pub)"
  type        = string
}

variable "my_ip_cidr" {
  description = "Your IP address in CIDR notation for SSH access (e.g. 1.2.3.4/32)"
  type        = string
}


