# SSH Security Group
resource "aws_security_group" "ssh_sg" {
  name        = "${var.project_id}-ssh-sg"
  description = "Security group for SSH access"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.allowed_ip_range
  }

  ingress {
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = var.allowed_ip_range
  }

  tags = {
    Project = var.project_id
  }
}

# Public HTTP Security Group
resource "aws_security_group" "public_http_sg" {
  name        = "${var.project_id}-public-http-sg"
  description = "Security group for public HTTP access"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = var.allowed_ip_range
  }

  ingress {
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = var.allowed_ip_range
  }

  tags = {
    Project = var.project_id
  }
}

# Private HTTP Security Group
resource "aws_security_group" "private_http_sg" {
  name        = "${var.project_id}-private-http-sg"
  description = "Security group for private HTTP access"
  vpc_id      = var.vpc_id

  ingress {
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.public_http_sg.id]
  }

  ingress {
    from_port       = -1
    to_port         = -1
    protocol        = "icmp"
    security_groups = [aws_security_group.public_http_sg.id]
  }

  tags = {
    Project = var.project_id
  }
}

# Get public instance network interface
data "aws_instance" "public_instance" {
  instance_id = var.public_instance_id
}

# Get private instance network interface
data "aws_instance" "private_instance" {
  instance_id = var.private_instance_id
}

# Attach SSH and Public HTTP security groups to Public instance
resource "aws_network_interface_sg_attachment" "public_ssh_attachment" {
  security_group_id    = aws_security_group.ssh_sg.id
  network_interface_id = data.aws_instance.public_instance.network_interface_id
}

resource "aws_network_interface_sg_attachment" "public_http_attachment" {
  security_group_id    = aws_security_group.public_http_sg.id
  network_interface_id = data.aws_instance.public_instance.network_interface_id
}

# Attach SSH and Private HTTP security groups to Private instance
resource "aws_network_interface_sg_attachment" "private_ssh_attachment" {
  security_group_id    = aws_security_group.ssh_sg.id
  network_interface_id = data.aws_instance.private_instance.network_interface_id
}

resource "aws_network_interface_sg_attachment" "private_http_attachment" {
  security_group_id    = aws_security_group.private_http_sg.id
  network_interface_id = data.aws_instance.private_instance.network_interface_id
}