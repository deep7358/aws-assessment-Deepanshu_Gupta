## Task 2 - EC2 Nginx Static Resume Site

This module provisions a Free Tier eligible `t2.micro` EC2 instance running Ubuntu in a public subnet and installs Nginx via `user_data`. The instance serves a simple static resume page from `/var/www/html/index.html`. A security group allows HTTP (port 80) from anywhere and SSH (port 22) only from your IP CIDR.

An SSH key pair is created from the local public key file path you provide, and password authentication is disabled for additional security. After deployment, capture screenshots of the EC2 instance details, the security group rules, and the running website in a browser, then destroy the resources to avoid charges.


