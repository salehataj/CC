
terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = local.common_tags
  }
}

# Network infrastructure module
module "network" {
  source = "./modules/network"

  name_prefix            = local.name_prefix
  common_tags            = local.common_tags
  ssh_allowed_cidr       = var.ssh_allowed_cidr
  dashboard_allowed_cidr = var.dashboard_allowed_cidr
}

# EC2 compute infrastructure module
module "compute" {
  source = "./modules/compute"

  name_prefix                 = local.name_prefix
  common_tags                 = local.common_tags
  subnet_id                   = module.network.public_subnet_id
  dashboard_security_group_id = module.network.dashboard_security_group_id
  managed_security_group_id   = module.network.managed_security_group_id

  instance_type          = var.instance_type
  managed_instance_count = var.managed_instance_count

  public_key = file(pathexpand("~/.ssh/project1-aws-key.pub"))
}
