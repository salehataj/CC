variable "env_prefix" {
  description = "Environment prefix for resource naming"
  type        = string
}
variable "instance_name" {
  description = "Name of the webserver, such as web-1"
  type        = string
}
variable "instance_suffix" {
  description = "Unique suffix for the EC2 key pair"
  type        = string
}
variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}
variable "ami_id" {
  description = "Amazon Machine Image ID"
  type        = string
}
variable "availability_zone" {
  description = "AWS availability zone"
  type        = string
}
variable "subnet_id" {
  description = "Public subnet ID where the EC2 instance will be launched"
  type        = string
}
variable "security_group_id" {
  description = "Security group ID attached to the EC2 instance"
  type        = string
}
variable "public_key" {
  description = "Path to the public SSH key file"
  type        = string
}
variable "script_path" {
  description = "Relative path to the server user-data script"
  type        = string
}
variable "common_tags" {
  description = "Common tags applied to AWS resources"
  type        = map(string)
}
