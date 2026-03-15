# ============================================================
# environments/dev/backend.tf
# Configures remote state storage for the dev environment.
#
# State is stored in S3 with DynamoDB locking so multiple
# team members can run Terraform safely without conflicts.
#
# To use: create the S3 bucket and DynamoDB table manually
# once, then run terraform init in this directory.
# ============================================================

terraform {
  backend "s3" {
    bucket         = "mahidhar-devops-terraform-state"
    key            = "3tier-app/dev/terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "terraform-state-lock"
    encrypt        = true
  }
}
