# ============================================================
# vpc.tf
# Creates the Virtual Private Cloud (VPC) — the isolated
# network boundary for all infrastructure resources.
# DNS support is enabled so EC2 instances get hostnames.
# ============================================================

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true  # Required for hostname resolution inside VPC
  enable_dns_hostnames = true  # Assigns public DNS names to EC2 instances

  tags = {
    Name = "${var.project_name}-${var.environment}-vpc"
  }
}
