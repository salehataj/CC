#!/bin/bash
set -e
# Update Amazon Linux packages
dnf upgrade -y
# Install Apache
dnf install -y httpd
# Start Apache after installation
systemctl enable httpd
# Obtain an IMDSv2 token
TOKEN=$(curl -s -X PUT \
  "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
# Retrieve EC2 instance metadata
LOCAL_IP=$(curl -s \
  -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/local-ipv4)
PUBLIC_IP=$(curl -s \
  -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/public-ipv4)
PUBLIC_HOSTNAME=$(curl -s \
  -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/public-hostname)
INSTANCE_ID=$(curl -s \
  -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/instance-id)
# Values supplied by Terraform's templatefile()
SERVER_NAME="${server_name}"
SERVER_ROLE="${server_role}"
# Create the custom Apache webpage
cat > /var/www/html/index.html <<HTML
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>$${SERVER_NAME} - Assignment 02</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #eef2f7;
            margin: 0;
            padding: 40px;
            text-align: center;
        }

        .container {
            background: white;
            max-width: 750px;
            margin: auto;
            padding: 35px;
            border-radius: 12px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
        }

        h1 {
            color: #14532d;
        }

        .role {
            display: inline-block;
            background: #dcfce7;
            color: #166534;
            padding: 10px 20px;
            border-radius: 20px;
            font-weight: bold;
        }

        table {
            width: 100%;
            margin-top: 25px;
            border-collapse: collapse;
            text-align: left;
        }

        td {
            padding: 13px;
            border-bottom: 1px solid #ddd;
            overflow-wrap: anywhere;
        }

        td:first-child {
            font-weight: bold;
            width: 40%;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>FJWU Cloud Computing - Assignment 02</h1>
        <h2>Apache Backend Server: $${SERVER_NAME}</h2>

        <p class="role">Server Role: $${SERVER_ROLE}</p>

        <table>
            <tr><td>Server Name</td><td>$${SERVER_NAME}</td></tr>
            <tr><td>Server Role</td><td>$${SERVER_ROLE}</td></tr>
            <tr><td>Instance ID</td><td>$${INSTANCE_ID}</td></tr>
            <tr><td>Private IP</td><td>$${LOCAL_IP}</td></tr>
            <tr><td>Public IP</td><td>$${PUBLIC_IP}</td></tr>
            <tr><td>Public Hostname</td><td>$${PUBLIC_HOSTNAME}</td></tr>
        </table>

        <p>Apache is running successfully.</p>
    </div>
</body>
</html>
HTML

# Set correct webpage permissions
chmod 644 /var/www/html/index.html

# Start Apache
systemctl restart httpd

echo "Apache setup completed for $${SERVER_NAME}"
