
locals {
  name_prefix = "${var.project_name}-${var.environment}"

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    Owner       = var.owner
    ManagedBy   = var.managed_by
  }

  resource_names = {
    vpc       = "${local.name_prefix}-vpc"
    subnet    = "${local.name_prefix}-public-subnet"
    dashboard = "${local.name_prefix}-dashboard"
    managed_1 = "${local.name_prefix}-managed-1"
    managed_2 = "${local.name_prefix}-managed-2"
  }
}
