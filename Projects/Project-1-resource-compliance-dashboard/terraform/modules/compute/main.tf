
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

# Create the dashboard EC2 instance.
resource "aws_instance" "dashboard" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [var.dashboard_security_group_id]
  key_name                    = aws_key_pair.project.key_name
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
