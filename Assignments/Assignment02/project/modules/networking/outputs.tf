
output "vpc_id" {
  description = "ID of the VPC supplied by the root configuration."
  value       = var.vpc_id
}

output "subnet_id" {
  description = "ID of the public subnet."
  value       = aws_subnet.public_subnet.id
}

output "igw_id" {
  description = "ID of the Internet Gateway."
  value       = aws_internet_gateway.igw.id
}

output "route_table_id" {
  description = "ID of the VPC main default route table."
  value       = aws_default_route_table.main_route_table.id
}
