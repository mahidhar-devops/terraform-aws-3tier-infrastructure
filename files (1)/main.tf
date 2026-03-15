# ============================================================
# environments/dev/main.tf
# Calls the root module and passes dev-specific variables.
# ============================================================

module "infrastructure" {
  source = "../../"

  aws_region   = var.aws_region
  project_name = var.project_name
  environment  = var.environment
  owner        = var.owner

  vpc_cidr             = var.vpc_cidr
  public_subnet_cidr   = var.public_subnet_cidr
  public_subnet_az     = var.public_subnet_az
  public_subnet_cidr_2 = var.public_subnet_cidr_2
  public_subnet_az_2   = var.public_subnet_az_2
  private_subnet_cidr  = var.private_subnet_cidr
  private_subnet_az    = var.private_subnet_az

  ami_id        = var.ami_id
  instance_type = var.instance_type
  key_pair_name = var.key_pair_name

  alb_name          = var.alb_name
  target_group_port = var.target_group_port
  health_check_path = var.health_check_path
}
