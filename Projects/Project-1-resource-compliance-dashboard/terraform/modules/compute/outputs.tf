
output "dashboard_instance_id" {
  description = "Dashboard EC2 instance ID"
  value       = aws_instance.dashboard.id
}

output "dashboard_public_ip" {
  description = "Dashboard EC2 public IP"
  value       = aws_instance.dashboard.public_ip
}

output "managed_instance_ids" {
  description = "IDs of the two managed EC2 instances"
  value       = aws_instance.managed[*].id
}

output "managed_private_ips" {
  description = "Private IPs of the managed EC2 instances"
  value       = aws_instance.managed[*].private_ip
}

output "managed_public_ips" {
  description = "Public IPs of the managed EC2 instances"
  value       = aws_instance.managed[*].public_ip
}

output "ssh_key_name" {
  description = "Name of the AWS registered SSH key pair"
  value       = aws_key_pair.project.key_name
}
