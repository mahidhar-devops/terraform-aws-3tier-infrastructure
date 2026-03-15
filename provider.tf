# ============================================================
# provider.tf
# Configures the AWS provider and Terraform version constraints.
# This tells Terraform which cloud provider to use and where
# to deploy resources (region: ap-south-1 = Mumbai).
# ============================================================

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  # Default tags applied to ALL resources automatically.
  # This ensures consistent tagging across the entire infrastructure.
  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
      Owner       = var.owner
    }
  }
}
