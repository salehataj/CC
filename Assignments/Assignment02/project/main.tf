terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    http = {
      source  = "hashicorp/http"
      version = "~> 3.0"
    }
  }
}
provider "aws" {
  region = var.aws_region
}
# 1. CREATE THE MAIN VPC
resource "aws_vpc" "myapp_vpc" {
  cidr_block           = var.vpc_cidr_block
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(local.common_tags, {
    Name = "${var.env_prefix}-vpc"
  })
}
# 2. CONNECT THE NETWORKING MODULE
module "networking" {
  source                 = "./modules/networking"
  vpc_id                 = aws_vpc.myapp_vpc.id
  default_route_table_id = aws_vpc.myapp_vpc.default_route_table_id

  subnet_cidr_block = var.subnet_cidr_block
  availability_zone = var.availability_zone
  env_prefix        = var.env_prefix
}
# 3. CONNECT THE SECURITY MODULE
module "security" {
  source     = "./modules/security"
  vpc_id     = aws_vpc.myapp_vpc.id
  env_prefix = var.env_prefix
  my_ip      = local.my_ip
}
# 4. CREATE THE NGINX PROXY SERVER
module "nginx_server" {
  source = "./modules/webserver"

  env_prefix        = var.env_prefix
  instance_name     = "nginx-proxy"
  instance_suffix   = "nginx"
  instance_type     = var.instance_type
  ami_id            = var.ami_id
  availability_zone = var.availability_zone

  subnet_id         = module.networking.subnet_id
  security_group_id = module.security.nginx_sg_id

  public_key  = var.public_key
  script_path = "scripts/nginx-setup.sh"

  common_tags = local.common_tags
}
# 5. CREATE THREE APACHE BACKEND SERVERS
module "backend_servers" {
  source = "./modules/webserver"
  for_each = {
    for server in local.backend_servers : server.name => server
  }
  env_prefix        = var.env_prefix
  instance_name     = each.value.name
  instance_suffix   = each.value.suffix
  instance_type     = var.instance_type
  ami_id            = var.ami_id
  availability_zone = var.availability_zone

  subnet_id         = module.networking.subnet_id
  security_group_id = module.security.backend_sg_id

  public_key  = var.public_key
  script_path = each.value.script_path

  common_tags = local.common_tags
}
