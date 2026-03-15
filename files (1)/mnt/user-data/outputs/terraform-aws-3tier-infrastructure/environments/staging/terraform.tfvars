# ============================================================
# environments/staging/terraform.tfvars
# Staging environment — mirrors prod size, used for QA & UAT.
# Larger instance than dev; same region as prod.
# ============================================================

aws_region   = "ap-south-1"
project_name = "3tier-app"
environment  = "staging"
owner        = "mahidhar-devops"

# Networking — separate CIDR range from dev to avoid conflicts
vpc_cidr             = "10.1.0.0/16"
public_subnet_cidr   = "10.1.1.0/24"
public_subnet_az     = "ap-south-1a"
public_subnet_cidr_2 = "10.1.3.0/24"
public_subnet_az_2   = "ap-south-1b"
private_subnet_cidr  = "10.1.2.0/24"
private_subnet_az    = "ap-south-1b"

# EC2 — slightly larger for realistic load testing
ami_id        = "ami-0f58b397bc5c1f2e8"
instance_type = "t3.small"
key_pair_name = ""

# ALB
alb_name          = "3tier-app-staging-alb"
target_group_port = 80
health_check_path = "/"
