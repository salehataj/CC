# VPC ID
output "vpc_id" {
  description = "ID of the main VPC"
  value       = aws_vpc.myapp_vpc.id
}

# Public subnet ID
output "subnet_id" {
  description = "ID of the public subnet"
  value       = module.networking.subnet_id
}

# Internet Gateway ID
output "igw_id" {
  description = "ID of the Internet Gateway"
  value       = module.networking.igw_id
}

# Main route table ID
output "route_table_id" {
  description = "ID of the VPC main route table"
  value       = module.networking.route_table_id
}

# Nginx public IP
output "nginx_public_ip" {
  description = "Public IP address of the Nginx proxy"
  value       = module.nginx_server.public_ip
}

# Nginx EC2 instance ID
output "nginx_instance_id" {
  description = "EC2 instance ID of the Nginx proxy"
  value       = module.nginx_server.instance_id
}

# Backend server information
output "backend_servers_info" {
  description = "Instance IDs and IP addresses of all Apache backend servers"

  value = {
    for name, server in module.backend_servers : name => {
      instance_id = server.instance_id
      public_ip   = server.public_ip
      private_ip  = server.private_ip
    }
  }
}

# Configuration guide
output "configuration_guide" {
  description = "Instructions for configuring and testing the web stack"

  value = <<-EOT
    Assignment 02 - Multi-Tier Web Stack

    1. Access the Nginx proxy using its public IP.
    2. Configure the Nginx upstream servers using the private IP addresses
       of web-1, web-2, and web-3.
    3. Use web-1 and web-2 as primary Apache servers.
    4. Use web-3 as the backup Apache server.
    5. Test HTTP-to-HTTPS redirection and HTTPS access.
    6. Verify load balancing, caching, health checks, and failover.
  EOT
}
