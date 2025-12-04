## Task 3 - Highly Available ALB + Auto Scaling Group

This module builds a highly available web tier using an Internet-facing Application Load Balancer in public subnets and an Auto Scaling Group of EC2 instances in private subnets. Traffic from the Internet flows into the ALB, is routed to a target group, and then distributed across Nginx instances in the private subnets. The same `user_data` pattern is used to install Nginx and serve a static resume page.

Separate security groups restrict traffic so that the ALB only accepts HTTP from the Internet, while instances accept HTTP only from the ALB and SSH only from your IP. After deploying, capture screenshots of the ALB, target group, Auto Scaling Group, and EC2 instances, then destroy the resources promptly to minimize ALB and NAT Gateway costs.


