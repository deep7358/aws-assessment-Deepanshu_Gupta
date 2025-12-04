## Task 5 - High-Level Scalable Web App Architecture Diagram

This folder describes a highly scalable web application architecture that can support around 10,000 concurrent users. The design uses public and private subnets across multiple Availability Zones, with an Internet-facing Application Load Balancer (ALB) distributing traffic to an Auto Scaling Group (ASG) of EC2 instances in private subnets. A multi-AZ Amazon RDS/Aurora database provides a durable data tier, while ElastiCache for Redis improves performance through caching. AWS WAF and Amazon CloudFront help protect and accelerate the application at the edge, and Amazon CloudWatch provides logging, metrics, and alarms for observability.

To build the diagram in draw.io:
- Open draw.io, create a new blank diagram, and search for the AWS icon library (enable it if needed).
- Drag VPC, subnet, ALB, EC2, RDS/Aurora, ElastiCache, WAF, CloudFront, and CloudWatch icons onto the canvas and arrange them in tiers (Edge, Web, App, Data).
- Use arrows to show the traffic path: Internet → CloudFront/WAF → ALB → EC2 ASG in private subnets → RDS/Aurora and ElastiCache, with CloudWatch connected to all components for monitoring.
- Save the diagram as `diagram.drawio` in this folder and export a PNG named `diagram.png` into the same location.

The included `diagram.png` file is a simple placeholder; replace it with the actual diagram exported from draw.io.


