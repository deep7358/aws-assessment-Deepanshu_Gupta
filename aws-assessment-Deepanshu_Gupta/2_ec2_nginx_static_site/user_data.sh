#!/bin/bash
set -xe

# Update packages and install nginx
apt-get update -y
apt-get install -y nginx

# Simple static resume content
cat > /var/www/html/index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Deepanshu_Gupta - Resume</title>
  <style>
    body { font-family: Arial, sans-serif; margin: 40px; }
    h1 { color: #2c3e50; }
    h2 { color: #34495e; }
  </style>
</head>
<body>
  <h1>Deepanshu_Gupta</h1>
  <h2>Cloud / DevOps Engineer</h2>
  <p>This is a placeholder static resume hosted on an Nginx server deployed via Terraform.</p>
  <ul>
    <li>AWS, Terraform, CI/CD</li>
    <li>Linux, Networking, Security Best Practices</li>
  </ul>
</body>
</html>
EOF

systemctl enable nginx
systemctl restart nginx

# Harden SSH: disable password authentication
sed -i 's/^#PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config || true
sed -i 's/^PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config || true
systemctl restart sshd


