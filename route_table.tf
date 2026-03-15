# ============================================================
# route_table.tf
# Configures routing rules that determine how traffic flows
# between subnets and to/from the internet.
#
# Public Route Table:
#   - Routes all outbound traffic (0.0.0.0/0) to the IGW.
#   - Associated with both public subnets.
#   - Allows ALB to receive internet traffic.
#
# Private Subnet:
#   - Uses the VPC's default route table (no IGW route).
#   - EC2 instances have no direct internet access.
#   - They only receive traffic forwarded by the ALB.
# ============================================================

# --- Public Route Table ---
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  # Default route: send all unmatched traffic to the Internet Gateway
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-public-rt"
  }
}

# --- Associate Public Route Table with Public Subnet 1 ---
resource "aws_route_table_association" "public_1" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public.id
}

# --- Associate Public Route Table with Public Subnet 2 ---
resource "aws_route_table_association" "public_2" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public.id
}

# Note: The private subnet uses the VPC default route table,
# which only has a local route (10.0.0.0/16 → local).
# No explicit association is needed — it's the default.
