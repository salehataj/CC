#!/bin/bash
set -e
# Update Amazon Linux packages
dnf upgrade -y
# Install Nginx and OpenSSL
dnf install -y nginx openssl
# Create SSL certificate directories
mkdir -p /etc/nginx/ssl
# Obtain public IP using IMDSv2
TOKEN=$(curl -s -X PUT \
  "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
PUBLIC_IP=$(curl -s \
  -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/public-ipv4)
# Generate a self-signed SSL certificate
openssl req -x509 -nodes -days 365 \
  -newkey rsa:2048 \
  -keyout /etc/nginx/ssl/nginx.key \
  -out /etc/nginx/ssl/nginx.crt \
  -subj "/C=PK/ST=Punjab/L=Rawalpindi/O=FJWU/OU=CloudComputing/CN=$${PUBLIC_IP}" \
  -addext "subjectAltName=IP:$${PUBLIC_IP}"
chmod 600 /etc/nginx/ssl/nginx.key
chmod 644 /etc/nginx/ssl/nginx.crt
# Create Nginx configuration
cat > /etc/nginx/conf.d/assignment02.conf <<'NGINX'
# Cache configuration
proxy_cache_path /var/cache/nginx/assignment02
    levels=1:2
    keys_zone=assignment_cache:10m
    max_size=100m
    inactive=60m
    use_temp_path=off;
# Backend server pool
upstream apache_backend {
    least_conn;
    server 127.0.0.1:8081;
    server 127.0.0.1:8082;
    server 127.0.0.1:8083 backup;
    keepalive 16;
}
# HTTP to HTTPS redirect
server {
    listen 80;
    server_name _;
    return 301 https://$host$request_uri;
}
# HTTPS reverse proxy
server {
    listen 443 ssl;
    server_name _;
    ssl_certificate /etc/nginx/ssl/nginx.crt;
    ssl_certificate_key /etc/nginx/ssl/nginx.key;
    ssl_protocols TLSv1.2 TLSv1.3;
    add_header X-Content-Type-Options nosniff always;
    add_header X-Frame-Options SAMEORIGIN always;
    add_header Referrer-Policy strict-origin-when-cross-origin always;
    proxy_cache assignment_cache;
    proxy_cache_valid 200 10m;
    proxy_cache_methods GET HEAD;
    add_header X-Cache-Status $upstream_cache_status always;
    location / {
        proxy_pass http://apache_backend;
        proxy_http_version 1.1;
        proxy_set_header Connection "";

        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # Direct backend testing without caching
    location /backend-check {
        proxy_pass http://apache_backend/;

        proxy_cache off;

        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    location /health {
        access_log off;
        default_type text/plain;
        return 200 "Nginx is healthy\n";
    }
}
NGINX

# Prepare cache directory
mkdir -p /var/cache/nginx/assignment02
chown -R nginx:nginx /var/cache/nginx

# Enable and start Nginx
systemctl enable nginx

# Validate Nginx configuration
nginx -t

# Restart Nginx
systemctl restart nginx

echo "Nginx reverse proxy setup completed."
