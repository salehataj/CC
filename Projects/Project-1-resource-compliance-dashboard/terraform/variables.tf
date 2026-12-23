
variable "aws_region" {
  description = "AWS region for all project resources"
  type        = string
  default     = "ap-southeast-1"

  validation {
    condition     = var.aws_region == "ap-southeast-1"
    error_message = "This project must use the Singapore region (ap-southeast-1)."
  }
}

variable "project_name" {
  description = "Project identifier used in resource names and tags"
  type        = string
  default     = "aws-resource-compliance-dashboard"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "development"

  validation {
    condition     = contains(["development", "testing", "production"], var.environment)
    error_message = "Environment must be development, testing, or production."
  }
}

variable "owner" {
  description = "Owner tag value"
  type        = string
  default     = "ProjectOwner"
}

variable "managed_by" {
  description = "ManagedBy tag value"
  type        = string
  default     = "Terraform"
}

variable "ssh_allowed_cidr" {
  description = "Public IP allowed to SSH into the EC2 instances"
  type        = string
  default     = "4.240.18.225/32"

  validation {
    condition     = can(cidrhost(var.ssh_allowed_cidr, 0))
    error_message = "Provide a valid CIDR block for SSH access."
  }
}

variable "dashboard_allowed_cidr" {
  description = "Client CIDR allowed to access the dashboard over HTTP and HTTPS"
  type        = string
  default     = "0.0.0.0/0"

  validation {
    condition     = can(cidrhost(var.dashboard_allowed_cidr, 0))
    error_message = "Provide a valid CIDR block for dashboard access."
  }
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "managed_instance_count" {
  description = "Number of managed EC2 instances required by the project"
  type        = number
  default     = 2

  validation {
    condition     = var.managed_instance_count == 2
    error_message = "The project requires exactly two managed EC2 instances."
  }
}
