# ============================================================
# variables.tf
# Declares all input variables used throughout the project.
# Actual values are provided via terraform.tfvars or CLI flags.
# Using variables avoids hardcoding and makes the project
# reusable across environments (dev / staging / prod).
# ============================================================

# ----------------------------
# General / Global
# ----------------------------

variable "aws_region" {
  description = "AWS region where all resources will be deployed"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Short name for the project, used as a prefix in resource names"
  type        = string
  default     = "3tier-app"
}

variable "environment" {
  description = "Deployment environment (dev | staging | prod)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "owner" {
  description = "Name or team responsible for this infrastructure (used in tags)"
  type        = string
  default     = "devops-team"
}

# ----------------------------
# Networking
# ----------------------------

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet (ALB lives here)"
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "CIDR block for the private subnet (EC2 app servers live here)"
  type        = string
  default     = "10.0.2.0/24"
}

variable "public_subnet_az" {
  description = "Availability Zone for the public subnet"
  type        = string
  default     = "ap-south-1a"
}

variable "private_subnet_az" {
  description = "Availability Zone for the private subnet"
  type        = string
  default     = "ap-south-1b"
}

# Second public subnet required by ALB (ALB needs at least 2 AZs)
variable "public_subnet_cidr_2" {
  description = "CIDR block for the second public subnet (required by ALB)"
  type        = string
  default     = "10.0.3.0/24"
}

variable "public_subnet_az_2" {
  description = "Availability Zone for the second public subnet"
  type        = string
  default     = "ap-south-1b"
}

# ----------------------------
# EC2
# ----------------------------

variable "ami_id" {
  description = "AMI ID for EC2 instances (Amazon Linux 2023 in ap-south-1)"
  type        = string
  default     = "ami-0f58b397bc5c1f2e8" # Amazon Linux 2023 – ap-south-1
}

variable "instance_type" {
  description = "EC2 instance type for the application server"
  type        = string
  default     = "t2.micro"
}

variable "key_pair_name" {
  description = "Name of an existing EC2 Key Pair for SSH access (leave empty to skip)"
  type        = string
  default     = ""
}

# ----------------------------
# ALB
# ----------------------------

variable "alb_name" {
  description = "Name for the Application Load Balancer"
  type        = string
  default     = "3tier-app-alb"
}

variable "target_group_port" {
  description = "Port on which EC2 instances receive traffic from the ALB"
  type        = number
  default     = 80
}

variable "health_check_path" {
  description = "HTTP path used by the ALB health check"
  type        = string
  default     = "/"
}
