# ============================================================
# subnet.tf
# Defines the public and private subnets inside the VPC.
#
# Public Subnets  → Internet-facing resources (ALB).
#                   map_public_ip_on_launch = true means any
#                   EC2 launched here gets a public IP automatically.
#
# Private Subnet  → Internal resources (EC2 app servers).
#                   No direct internet access — traffic routes
#                   only through the ALB.
#
# Note: AWS ALB requires a minimum of 2 subnets in different AZs.
# Two public subnets are created to satisfy this requirement.
# ============================================================

# --- Public Subnet 1 (ALB primary) ---
resource "aws_subnet" "public_1" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = var.public_subnet_az
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-${var.environment}-public-subnet-1"
    Tier = "Public"
  }
}

# --- Public Subnet 2 (ALB secondary – different AZ for HA) ---
resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidr_2
  availability_zone       = var.public_subnet_az_2
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-${var.environment}-public-subnet-2"
    Tier = "Public"
  }
}

# --- Private Subnet (EC2 App Servers) ---
resource "aws_subnet" "private" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.private_subnet_cidr
  availability_zone       = var.private_subnet_az
  map_public_ip_on_launch = false # Private — no automatic public IPs

  tags = {
    Name = "${var.project_name}-${var.environment}-private-subnet"
    Tier = "Private"
  }
}
