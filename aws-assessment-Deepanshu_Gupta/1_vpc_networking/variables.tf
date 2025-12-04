// Variables for VPC networking

variable "region" {
  description = "AWS region to deploy the VPC"
  type        = string
  default     = "ap-south-1"
}

variable "name_prefix" {
  description = "Prefix used for naming and tagging AWS resources (e.g. Deepanshu_Gupta)"
  type        = string
  default     = "Deepanshu_Gupta"
}


