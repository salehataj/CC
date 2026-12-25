
variable "vpc_id" {
  description = "ID of the VPC created in the root Terraform configuration."
  type        = string
}

variable "default_route_table_id" {
  description = "ID of the VPC main default route table managed by this module."
  type        = string
}

variable "subnet_cidr_block" {
  description = "IPv4 CIDR block assigned to the public subnet."
  type        = string
}

variable "availability_zone" {
  description = "AWS Availability Zone where the public subnet is created."
  type        = string
}

variable "env_prefix" {
  description = "Environment prefix used for naming and tagging networking resources."
  type        = string
}
