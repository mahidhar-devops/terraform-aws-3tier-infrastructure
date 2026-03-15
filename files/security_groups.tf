# ============================================================
# security_groups.tf
# Defines firewall rules (Security Groups) for each layer.
#
# Three security groups are created:
#
#   1. alb_sg  — Applied to the Application Load Balancer.
#                Allows inbound HTTP (80) from the internet.
#                Allows all outbound (to forward to EC2).
#
#   2. ec2_sg  — Applied to EC2 app server instances.
#                Allows inbound HTTP ONLY from the ALB security group.
#                Optionally allows SSH from a trusted CIDR.
#                No direct internet access.
#
#   3. ssh_sg  — (Optional) Allows SSH for debug/bastion access.
#
# Security principle: least privilege — each layer only accepts
# traffic from the layer directly above it.
# ============================================================

# --- ALB Security Group ---
resource "aws_security_group" "alb_sg" {
  name        = "${var.project_name}-${var.environment}-alb-sg"
  description = "Allow HTTP traffic from the internet to the ALB"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP from internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS from internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-alb-sg"
  }
}

# --- EC2 App Server Security Group ---
resource "aws_security_group" "ec2_sg" {
  name        = "${var.project_name}-${var.environment}-ec2-sg"
  description = "Allow HTTP only from ALB; deny direct internet access"
  vpc_id      = aws_vpc.main.id

  # Inbound: Allow HTTP ONLY from the ALB security group (not the internet).
  # Users cannot bypass the load balancer to reach EC2 directly.
  ingress {
    description     = "HTTP from ALB only"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-ec2-sg"
  }
}

# --- SSH Security Group (Optional / Debug) ---
# Attach this SG to an EC2 instance when SSH access is needed.
# In production, restrict cidr_blocks to a bastion host IP.
resource "aws_security_group" "ssh_sg" {
  name        = "${var.project_name}-${var.environment}-ssh-sg"
  description = "Allow SSH for debugging purposes (restrict CIDR in production)"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SSH access for debugging"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    # WARNING: Replace with your IP or bastion CIDR in production.
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-ssh-sg"
  }
}
