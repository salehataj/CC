output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.webserver.id
}

output "public_ip" {
  description = "Public IPv4 address of the EC2 instance"
  value       = aws_instance.webserver.public_ip
}

output "private_ip" {
  description = "Private IPv4 address of the EC2 instance"
  value       = aws_instance.webserver.private_ip
}
