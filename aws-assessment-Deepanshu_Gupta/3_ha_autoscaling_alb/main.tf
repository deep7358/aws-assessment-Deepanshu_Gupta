// Task 3 - Highly Available ALB + Auto Scaling Group
// Internet-facing ALB in public subnets, ASG in private subnets running Nginx via user_data.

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

// --------------------------------------
// Data: Ubuntu AMI for launch template
// --------------------------------------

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

// --------------------------------------
// IAM role and instance profile for EC2
// --------------------------------------

data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "ec2_role" {
  name               = "${var.name_prefix}_ec2_role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json
}

// Attach basic CloudWatch agent / logs policy (managed AWS policy)
resource "aws_iam_role_policy_attachment" "cw_attach" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "${var.name_prefix}_ec2_instance_profile"
  role = aws_iam_role.ec2_role.name
}

// --------------------------------------
// Key pair for SSH into instances
// --------------------------------------

resource "aws_key_pair" "this" {
  key_name   = "${var.name_prefix}_alb_asg_keypair"
  public_key = file(var.public_key_path)
}

// --------------------------------------
// Security Groups
// --------------------------------------

// ALB security group: allow HTTP from Internet
resource "aws_security_group" "alb_sg" {
  name        = "${var.name_prefix}_alb_sg"
  description = "Deepanshu_Gupta ALB security group"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.name_prefix}_alb_sg"
  }
}

// Instance security group: allow HTTP from ALB only, SSH from your IP
resource "aws_security_group" "instance_sg" {
  name        = "${var.name_prefix}_instance_sg"
  description = "Deepanshu_Gupta ASG instance security group"
  vpc_id      = var.vpc_id

  // HTTP from ALB security group
  ingress {
    description                = "HTTP from ALB"
    from_port                  = 80
    to_port                    = 80
    protocol                   = "tcp"
    security_groups            = [aws_security_group.alb_sg.id]
  }

  // SSH from admin IP
  ingress {
    description = "SSH from admin IP"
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
    Name = "${var.name_prefix}_instance_sg"
  }
}

// --------------------------------------
// Launch Template for ASG
// --------------------------------------

// User data installs nginx and serves a simple static resume page
locals {
  user_data = <<-EOF
              #!/bin/bash
              set -xe
              apt-get update -y
              apt-get install -y nginx

              cat > /var/www/html/index.html << 'HTML'
              <!DOCTYPE html>
              <html lang="en">
              <head>
                <meta charset="UTF-8">
                <title>Deepanshu_Gupta - Resume (ASG)</title>
                <style>
                  body { font-family: Arial, sans-serif; margin: 40px; }
                  h1 { color: #2c3e50; }
                  h2 { color: #34495e; }
                </style>
              </head>
              <body>
                <h1>Deepanshu_Gupta</h1>
                <h2>Highly Available Resume Site (ALB + ASG)</h2>
                <p>This page is served by an EC2 instance in an Auto Scaling Group behind an Application Load Balancer.</p>
              </body>
              </html>
              HTML

              systemctl enable nginx
              systemctl restart nginx

              # Harden SSH: disable password authentication
              sed -i 's/^#PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config || true
              sed -i 's/^PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config || true
              systemctl restart sshd
              EOF
}

resource "aws_launch_template" "this" {
  name_prefix   = "${var.name_prefix}_lt_"
  image_id      = data.aws_ami.ubuntu.id
  instance_type = "t2.micro"

  key_name = aws_key_pair.this.key_name

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_profile.name
  }

  vpc_security_group_ids = [aws_security_group.instance_sg.id]

  user_data = base64encode(local.user_data)

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "${var.name_prefix}_asg_instance"
    }
  }

  tags = {
    Name = "${var.name_prefix}_launch_template"
  }
}

// --------------------------------------
// ALB, Target Group, Listener
// --------------------------------------

resource "aws_lb" "this" {
  name               = "${var.name_prefix}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = var.public_subnet_ids

  tags = {
    Name = "${var.name_prefix}_alb"
  }
}

resource "aws_lb_target_group" "this" {
  name     = "${var.name_prefix}-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = "/"
    healthy_threshold   = 3
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
    matcher             = "200-399"
  }

  tags = {
    Name = "${var.name_prefix}_tg"
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this.arn
  }
}

// --------------------------------------
// Auto Scaling Group
// --------------------------------------

resource "aws_autoscaling_group" "this" {
  name                      = "${var.name_prefix}_asg"
  vpc_zone_identifier       = var.private_subnet_ids
  min_size                  = 1
  desired_capacity          = 2
  max_size                  = 3
  health_check_type         = "EC2"
  health_check_grace_period = 60

  launch_template {
    id      = aws_launch_template.this.id
    version = "$Latest"
  }

  target_group_arns = [aws_lb_target_group.this.arn]

  tag {
    key                 = "Name"
    value               = "${var.name_prefix}_asg_instance"
    propagate_at_launch = true
  }
}


