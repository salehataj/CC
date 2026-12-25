data "http" "my_ip" {
  url = "https://icanhazip.com"
}

locals {
  # Automatically detect the public IPv4 address of the Codespace
  my_ip = "${chomp(data.http.my_ip.response_body)}/32"

  # Common tags applied to AWS resources
  common_tags = {
    Environment = var.env_prefix
    Project     = "Assignment-2"
    ManagedBy   = "Terraform"
  }

  # Backend server configuration
  backend_servers = var.backend_servers
}
