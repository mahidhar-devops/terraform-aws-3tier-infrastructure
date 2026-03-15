# ============================================================
# main.tf
# Entry point for the Terraform configuration.
#
# This file serves as the architectural index of the project.
# Resource definitions are split into dedicated files for
# readability and maintainability:
#
#   vpc.tf             → VPC
#   subnet.tf          → Public & private subnets
#   igw.tf             → Internet Gateway
#   route_table.tf     → Route tables & associations
#   security_groups.tf → Security groups (ALB, EC2, SSH)
#   alb.tf             → Application Load Balancer, Target Group, Listener
#   ec2.tf             → EC2 application server
#
# Data sources used across multiple files are defined here
# to avoid duplication.
# ============================================================

# Fetch the list of available AZs in the configured region.
# Used for reference in planning — not directly used in resource blocks
# since AZs are specified via variables for explicit control.
data "aws_availability_zones" "available" {
  state = "available"
}

# Fetch the current AWS account identity.
# Useful for constructing ARNs and for audit/logging purposes.
data "aws_caller_identity" "current" {}
