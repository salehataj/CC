
variable "aws_region" {
  description = "AWS region where Assignment 02 resources will be deployed."
  type        = string
}
variable "availability_zone" {
  description = "Availability Zone for the public subnet and EC2 instances."
  type        = string
}
variable "ami_id" {
  description = "Amazon Linux 2023 x86-64 AMI ID available in the selected AWS region."
  type        = string
}
variable "vpc_cidr_block" {
  description = "IPv4 CIDR block assigned to the Assignment 02 VPC."
  type        = string
  validation {
    condition     = can(cidrhost(var.vpc_cidr_block, 0)) && can(regex("^[0-9.]+/[0-9]+$", var.vpc_cidr_block))
    error_message = "The VPC CIDR must be a valid IPv4 CIDR block."
  }
}
variable "subnet_cidr_block" {
  description = "IPv4 CIDR block for the public subnet, which must be inside the VPC CIDR."
  type        = string

  validation {
    condition     = can(cidrhost(var.subnet_cidr_block, 0)) && can(regex("^[0-9.]+/[0-9]+$", var.subnet_cidr_block))
    error_message = "The subnet CIDR must be a valid IPv4 CIDR block."
  }
  validation {
    condition = can(
      tonumber(split("/", var.subnet_cidr_block)[1]) >=
      tonumber(split("/", var.vpc_cidr_block)[1]) &&
      tonumber(split(".", cidrhost(var.subnet_cidr_block, 0))[0]) * 16777216 +
      tonumber(split(".", cidrhost(var.subnet_cidr_block, 0))[1]) * 65536 +
      tonumber(split(".", cidrhost(var.subnet_cidr_block, 0))[2]) * 256 +
      tonumber(split(".", cidrhost(var.subnet_cidr_block, 0))[3])
      >=
      tonumber(split(".", cidrhost(var.vpc_cidr_block, 0))[0]) * 16777216 +
      tonumber(split(".", cidrhost(var.vpc_cidr_block, 0))[1]) * 65536 +
      tonumber(split(".", cidrhost(var.vpc_cidr_block, 0))[2]) * 256 +
      tonumber(split(".", cidrhost(var.vpc_cidr_block, 0))[3])
      &&
      tonumber(split(".", cidrhost(var.subnet_cidr_block, -1))[0]) * 16777216 +
      tonumber(split(".", cidrhost(var.subnet_cidr_block, -1))[1]) * 65536 +
      tonumber(split(".", cidrhost(var.subnet_cidr_block, -1))[2]) * 256 +
      tonumber(split(".", cidrhost(var.subnet_cidr_block, -1))[3])
      <=
      tonumber(split(".", cidrhost(var.vpc_cidr_block, -1))[0]) * 16777216 +
      tonumber(split(".", cidrhost(var.vpc_cidr_block, -1))[1]) * 65536 +
      tonumber(split(".", cidrhost(var.vpc_cidr_block, -1))[2]) * 256 +
      tonumber(split(".", cidrhost(var.vpc_cidr_block, -1))[3])
    )
    error_message = "The subnet CIDR must be completely contained within the VPC CIDR and cannot be larger than the VPC."
  }
}
variable "env_prefix" {
  description = "Unique environment prefix used to identify and tag Assignment 02 resources."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,19}$", var.env_prefix))
    error_message = "Use 3-20 lowercase letters, numbers, or hyphens, beginning with a letter."
  }
}
variable "instance_type" {
  description = "EC2 instance type used for the Nginx proxy and Apache backends."
  type        = string
}
variable "public_key" {
  description = "Path to the SSH public key file in the Codespace. Never provide the private key."
  type        = string
}
variable "backend_servers" {
  description = "Three Apache backend definitions with unique names, suffixes, and User Data script paths."

  type = list(object({
    name        = string
    suffix      = string
    script_path = string
  }))
  validation {
    condition = (
      length(var.backend_servers) == 3 &&
      length(toset([for server in var.backend_servers : server.name])) == 3 &&
      toset([for server in var.backend_servers : server.name]) == toset(["web-1", "web-2", "web-3"])
    )
    error_message = "Exactly three distinct backend servers named web-1, web-2, and web-3 are required."
  }
  validation {
    condition     = length(toset([for server in var.backend_servers : server.suffix])) == 3
    error_message = "Each backend server must have a unique suffix."
  }
}
