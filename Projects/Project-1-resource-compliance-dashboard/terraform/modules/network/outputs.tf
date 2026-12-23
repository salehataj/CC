
output "vpc_id" {
  description = "ID of the project VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = aws_subnet.public.id
}

output "dashboard_security_group_id" {
  description = "Dashboard security group ID"
  value       = aws_security_group.dashboard.id
}

output "managed_security_group_id" {
  description = "Managed EC2 security group ID"
  value       = aws_security_group.managed.id
}
