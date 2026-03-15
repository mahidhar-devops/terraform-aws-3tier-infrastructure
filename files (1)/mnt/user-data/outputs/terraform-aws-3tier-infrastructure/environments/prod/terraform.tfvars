# ============================================================
# environments/prod/terraform.tfvars
# Production environment — optimized for reliability & cost.
# Uses larger instance; deletion protection should be enabled.
# NEVER run terraform destroy on prod without team approval.
# ============================================================

aws_region   = "ap-south-1"
project_name = "3tier-app"
environment  = "prod"
owner        = "mahidhar-devops"

# Networking — separate CIDR range from dev/staging
vpc_cidr             = "10.2.0.0/16"
public_subnet_cidr   = "10.2.1.0/24"
public_subnet_az     = "ap-south-1a"
public_subnet_cidr_2 = "10.2.3.0/24"
public_subnet_az_2   = "ap-south-1b"
private_subnet_cidr  = "10.2.2.0/24"
private_subnet_az    = "ap-south-1b"

# EC2 — production-grade instance size
ami_id        = "ami-0f58b397bc5c1f2e8"
instance_type = "t3.medium"
key_pair_name = ""

# ALB
alb_name          = "3tier-app-prod-alb"
target_group_port = 80
health_check_path = "/"
