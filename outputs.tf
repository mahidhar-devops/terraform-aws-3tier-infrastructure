# ============================================================
# outputs.tf
# Displays important resource information after terraform apply.
# Outputs can also be consumed by other Terraform modules
# or CI/CD pipelines.
# ============================================================

# --- VPC ---
output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.main.cidr_block
}

# --- Subnets ---
output "public_subnet_1_id" {
  description = "ID of public subnet 1 (ALB primary)"
  value       = aws_subnet.public_1.id
}

output "public_subnet_2_id" {
  description = "ID of public subnet 2 (ALB secondary)"
  value       = aws_subnet.public_2.id
}

output "private_subnet_id" {
  description = "ID of the private subnet (EC2 app servers)"
  value       = aws_subnet.private.id
}

# --- ALB ---
output "alb_dns_name" {
  description = "Public DNS name of the Application Load Balancer — use this URL to access the app"
  value       = aws_lb.main.dns_name
}

output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = aws_lb.main.arn
}

output "alb_zone_id" {
  description = "Hosted zone ID of the ALB (used for Route 53 alias records)"
  value       = aws_lb.main.zone_id
}

output "app_url" {
  description = "HTTP URL to access the application via the load balancer"
  value       = "http://${aws_lb.main.dns_name}"
}

# --- EC2 ---
output "ec2_instance_id" {
  description = "ID of the EC2 app server instance"
  value       = aws_instance.app_server.id
}

output "ec2_private_ip" {
  description = "Private IP address of the EC2 app server"
  value       = aws_instance.app_server.private_ip
}

# --- Security Groups ---
output "alb_security_group_id" {
  description = "Security Group ID attached to the ALB"
  value       = aws_security_group.alb_sg.id
}

output "ec2_security_group_id" {
  description = "Security Group ID attached to EC2 instances"
  value       = aws_security_group.ec2_sg.id
}
