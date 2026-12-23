
# Find the latest Amazon Linux 2023 AMI in the selected region.
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Register the project's SSH public key with AWS.
resource "aws_key_pair" "project" {
  key_name   = "${var.name_prefix}-key"
  public_key = var.public_key

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-key"
  })
}

# IAM role trusted by EC2.
resource "aws_iam_role" "dashboard" {
  name = "${var.name_prefix}-dash-ro"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-dashboard-readonly-role"
  })
}

# Allow the dashboard collector to read EC2 inventory.
resource "aws_iam_role_policy" "dashboard_readonly" {
  name = "${var.name_prefix}-ec2-inventory-readonly"
  role = aws_iam_role.dashboard.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "ec2:DescribeInstances",
        "ec2:DescribeSecurityGroups",
        "sts:GetCallerIdentity"
      ]
      Resource = "*"
    }]
  })
}

# Instance profile makes the IAM role available to dashboard EC2.
resource "aws_iam_instance_profile" "dashboard" {
  name = "${var.name_prefix}-dashboard-profile"
  role = aws_iam_role.dashboard.name

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-dashboard-profile"
  })
}

# Create the dashboard EC2 instance.
resource "aws_instance" "dashboard" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [var.dashboard_security_group_id]
  key_name                    = aws_key_pair.project.key_name
  iam_instance_profile        = aws_iam_instance_profile.dashboard.name
  associate_public_ip_address = true

  user_data = <<-EOF
    #!/bin/bash
    dnf install -y python3
  EOF

  user_data_replace_on_change = true

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-dashboard"
    Role = "Dashboard"
  })
}

# Create exactly two managed EC2 instances.
resource "aws_instance" "managed" {
  count = var.managed_instance_count

  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [var.managed_security_group_id]
  key_name                    = aws_key_pair.project.key_name
  associate_public_ip_address = true

  user_data = <<-EOF
    #!/bin/bash
    dnf install -y python3
  EOF

  user_data_replace_on_change = true

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-managed-${count.index + 1}"
    Role = "Managed"
  })
}
