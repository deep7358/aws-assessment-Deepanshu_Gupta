## Task 1 - VPC Networking (Terraform)

This module creates a simple VPC networking stack using Terraform in the `ap-south-1` region. It provisions a VPC with CIDR `10.0.0.0/16`, two public subnets (`10.0.1.0/24` in `ap-south-1a`, `10.0.2.0/24` in `ap-south-1b`), and two private subnets (`10.0.11.0/24` in `ap-south-1a`, `10.0.12.0/24` in `ap-south-1b`). An Internet Gateway is attached to the VPC, and a NAT Gateway is created in the first public subnet.

Public route tables send `0.0.0.0/0` traffic to the Internet Gateway, while private route tables send `0.0.0.0/0` traffic through the NAT Gateway. All resources are tagged with a `Name` in the format `Deepanshu_Gupta_<resource>` using the `name_prefix` variable.

Suggested screenshots to capture in the `screenshots/` folder: VPC list page, subnets list, route tables (public and private), Internet Gateway, and NAT Gateway details.

