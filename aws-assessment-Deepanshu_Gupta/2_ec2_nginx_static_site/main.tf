// Task 2 - EC2 + Nginx Static Resume Site
// Provisions a t2.micro instance in a public subnet with Nginx serving a static resume.

terraform {
  required_version = ">= 1.3.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

// Read local SSH public key and create an AWS key pair
resource "aws_key_pair" "this" {
  key_name   = "${var.name_prefix}_keypair"
  public_key = file(var.public_key_path)
}

// Security group: allow HTTP from anywhere, SSH only from your IP
resource "aws_security_group" "this" {
  name        = "${var.name_prefix}_ec2_sg"
  description = "Security group for Deepanshu_Gupta EC2 Nginx instance"
  vpc_id      = var.vpc_id

  // HTTP from anywhere
  ingress {
    description = "Allow HTTP from Internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  // SSH from your IP only
  ingress {
    description = "Allow SSH from admin IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.name_prefix}_ec2_sg"
  }
}

// EC2 instance running Nginx and serving the static resume
resource "aws_instance" "this" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t2.micro"
  subnet_id              = var.public_subnet_id
  vpc_security_group_ids = [aws_security_group.this.id]
  key_name               = aws_key_pair.this.key_name

  user_data = file("${path.module}/user_data.sh")

  tags = {
    Name = "${var.name_prefix}_ec2_nginx"
  }
}

// Use the latest Ubuntu LTS AMI in the target region
data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"] // Canonical
}


