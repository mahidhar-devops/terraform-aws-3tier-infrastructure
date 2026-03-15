# ============================================================
# environments/dev/terraform.tfvars
# Development environment — cheap, minimal, for testing only.
# ============================================================

aws_region   = "ap-south-1"
project_name = "3tier-app"
environment  = "dev"
owner        = "mahidhar-devops"

# Networking
vpc_cidr             = "10.0.0.0/16"
public_subnet_cidr   = "10.0.1.0/24"
public_subnet_az     = "ap-south-1a"
public_subnet_cidr_2 = "10.0.3.0/24"
public_subnet_az_2   = "ap-south-1b"
private_subnet_cidr  = "10.0.2.0/24"
private_subnet_az    = "ap-south-1b"

# EC2 — smallest instance to minimize cost in dev
ami_id        = "ami-0f58b397bc5c1f2e8"  # Amazon Linux 2023 ap-south-1
instance_type = "t2.micro"
key_pair_name = ""

# ALB
alb_name          = "3tier-app-dev-alb"
target_group_port = 80
health_check_path = "/"
