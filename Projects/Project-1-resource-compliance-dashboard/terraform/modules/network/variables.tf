
variable "name_prefix" {
  description = "Prefix used for network resource names"
  type        = string
}

variable "common_tags" {
  description = "Common tags applied to network resources"
  type        = map(string)
}

variable "vpc_cidr" {
  description = "CIDR range for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR range for the public subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "availability_zone" {
  description = "Availability Zone for the public subnet"
  type        = string
  default     = "ap-southeast-1a"
}

variable "ssh_allowed_cidr" {
  description = "CIDR allowed to access EC2 instances using SSH"
  type        = string
}

variable "dashboard_allowed_cidr" {
  description = "CIDR allowed to access the dashboard"
  type        = string
}
