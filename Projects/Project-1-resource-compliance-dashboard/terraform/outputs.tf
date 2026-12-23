
output "vpc_id" {
  description = "Project VPC ID"
  value       = module.network.vpc_id
}

output "public_subnet_id" {
  description = "Project public subnet ID"
  value       = module.network.public_subnet_id
}

output "dashboard_instance_id" {
  description = "Dashboard EC2 instance ID"
  value       = module.compute.dashboard_instance_id
}

output "dashboard_public_ip" {
  description = "Dashboard EC2 public IP"
  value       = module.compute.dashboard_public_ip
}

output "managed_instance_ids" {
  description = "Two managed EC2 instance IDs"
  value       = module.compute.managed_instance_ids
}

output "managed_private_ips" {
  description = "Private IPs of managed instances"
  value       = module.compute.managed_private_ips
}

output "managed_public_ips" {
  description = "Public IPs of managed instances"
  value       = module.compute.managed_public_ips
}

output "ssh_key_name" {
  description = "Registered AWS SSH key pair name"
  value       = module.compute.ssh_key_name
}
