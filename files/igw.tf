# ============================================================
# igw.tf
# Creates the Internet Gateway (IGW) and attaches it to the VPC.
#
# The Internet Gateway is the gateway between the VPC and the
# public internet. Without it, nothing inside the VPC can
# reach or be reached from the internet.
#
# Only the public subnets route through this IGW.
# Private subnets intentionally have no IGW route.
# ============================================================

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id # Attach IGW to our VPC

  tags = {
    Name = "${var.project_name}-${var.environment}-igw"
  }
}
