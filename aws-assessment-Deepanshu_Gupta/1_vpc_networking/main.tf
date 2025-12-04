// Task 1 - VPC Networking
// Creates a VPC with 2 public and 2 private subnets, an Internet Gateway, and a NAT Gateway
// CIDR layout:
// - VPC:           10.0.0.0/16
// - Public A:      10.0.1.0/24  (ap-south-1a)
// - Public B:      10.0.2.0/24  (ap-south-1b)
// - Private A:     10.0.11.0/24 (ap-south-1a)
// - Private B:     10.0.12.0/24 (ap-south-1b)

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

// ---------------------------
// VPC
// ---------------------------

resource "aws_vpc" "this" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${var.name_prefix}_vpc"
  }
}

// ---------------------------
// Subnets
// ---------------------------

// Public subnets (one in each AZ)
resource "aws_subnet" "public_a" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "${var.region}a"
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.name_prefix}_public_subnet_a"
  }
}

resource "aws_subnet" "public_b" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "${var.region}b"
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.name_prefix}_public_subnet_b"
  }
}

// Private subnets (one in each AZ)
resource "aws_subnet" "private_a" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = "10.0.11.0/24"
  availability_zone = "${var.region}a"

  tags = {
    Name = "${var.name_prefix}_private_subnet_a"
  }
}

resource "aws_subnet" "private_b" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = "10.0.12.0/24"
  availability_zone = "${var.region}b"

  tags = {
    Name = "${var.name_prefix}_private_subnet_b"
  }
}

// ---------------------------
// Internet Gateway & NAT
// ---------------------------

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "${var.name_prefix}_igw"
  }
}

// Elastic IP for the NAT Gateway (must be in a public subnet)
resource "aws_eip" "nat_eip" {
  vpc = true

  tags = {
    Name = "${var.name_prefix}_nat_eip"
  }
}

// NAT Gateway in public subnet A
resource "aws_nat_gateway" "this" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public_a.id

  tags = {
    Name = "${var.name_prefix}_nat_gw"
  }

  depends_on = [aws_internet_gateway.this]
}

// ---------------------------
// Route Tables
// ---------------------------

// Public route table: route all Internet traffic directly to the Internet Gateway
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }

  tags = {
    Name = "${var.name_prefix}_public_rt"
  }
}

// Associate public route table with public subnets
resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_b" {
  subnet_id      = aws_subnet.public_b.id
  route_table_id = aws_route_table.public.id
}

// Private route table: route Internet-bound traffic via the NAT Gateway
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.this.id
  }

  tags = {
    Name = "${var.name_prefix}_private_rt"
  }
}

// Associate private route table with private subnets
resource "aws_route_table_association" "private_a" {
  subnet_id      = aws_subnet.private_a.id
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "private_b" {
  subnet_id      = aws_subnet.private_b.id
  route_table_id = aws_route_table.private.id
}


