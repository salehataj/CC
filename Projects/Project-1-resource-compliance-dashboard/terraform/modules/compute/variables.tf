
variable "name_prefix" {
  description = "Prefix for EC2 resource names"
  type        = string
}

variable "common_tags" {
  description = "Common tags applied to EC2 resources"
  type        = map(string)
}

variable "subnet_id" {
  description = "Public subnet where EC2 instances will be deployed"
  type        = string
}

variable "dashboard_security_group_id" {
  description = "Security group for the dashboard EC2"
  type        = string
}

variable "managed_security_group_id" {
  description = "Security group for managed EC2 instances"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "managed_instance_count" {
  description = "Number of managed EC2 instances"
  type        = number

  validation {
    condition     = var.managed_instance_count == 2
    error_message = "Exactly two managed EC2 instances are required."
  }
}

variable "public_key" {
  description = "SSH public key content"
  type        = string
  sensitive   = true
}
