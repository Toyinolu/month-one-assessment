#!/bin/bash
set -e

# Update packages and install Apache
yum update -y
yum install -y httpd

# Enable and start Apache
systemctl enable httpd
systemctl start httpd

# Fetch instance metadata
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/instance-id)
AZ=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/placement/availability-zone)
PRIVATE_IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/local-ipv4)

# Create homepage showing instance metadata
cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html>
<head>
  <title>TechCorp Web Server</title>
  <style>
    body { font-family: sans-serif; max-width: 720px; margin: 60px auto; padding: 0 20px; }
    h1 { color: #232f3e; }
    .row { display: flex; gap: 12px; padding: 8px 0; border-bottom: 1px solid #eee; }
    .label { font-weight: bold; min-width: 200px; }
  </style>
</head>
<body>
  <h1>TechCorp Web Server</h1>
  <p>This page is served by an EC2 instance behind the Application Load Balancer.</p>
  <div class="row"><div class="label">Instance ID</div><div>$INSTANCE_ID</div></div>
  <div class="row"><div class="label">Availability Zone</div><div>$AZ</div></div>
  <div class="row"><div class="label">Private IP</div><div>$PRIVATE_IP</div></div>
</body>
</html>
EOF

# Enable password authentication for SSH from bastion
echo "ec2-user:${ssh_password}" | chpasswd
sed -i 's/^PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
sed -i 's/^#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config
systemctl restart sshd
