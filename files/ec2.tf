# ============================================================
# ec2.tf
# Launches the EC2 application server in the private subnet.
#
# Key design decisions:
#   - Placed in the PRIVATE subnet — no direct internet access.
#   - Only reachable via the ALB (enforced by security group rules).
#   - User data bootstraps a simple web server on startup,
#     so the ALB health checks pass immediately.
#   - SSH SG is attached but can be removed in production.
#
# In a production setup, this would be replaced by an
# Auto Scaling Group (ASG) for elasticity and fault tolerance.
# ============================================================

locals {
  # Build the list of security groups dynamically.
  # Always attach ec2_sg; add ssh_sg only if a key pair is provided.
  ec2_security_groups = var.key_pair_name != "" ? [
    aws_security_group.ec2_sg.id,
    aws_security_group.ssh_sg.id
  ] : [aws_security_group.ec2_sg.id]
}

resource "aws_instance" "app_server" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.private.id     # Private subnet — no public IP
  vpc_security_group_ids = local.ec2_security_groups

  # Only attach a key pair if one is specified in variables
  key_name = var.key_pair_name != "" ? var.key_pair_name : null

  # User data: runs on first boot to install and start a web server.
  # This ensures the ALB health check (GET /) returns HTTP 200.
  user_data = base64encode(<<-EOT
    #!/bin/bash
    # Update packages
    yum update -y

    # Install Apache HTTP server
    yum install -y httpd

    # Start and enable Apache to run on reboot
    systemctl start httpd
    systemctl enable httpd

    # Create a simple index page showing instance metadata
    TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
      -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
    INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
      http://169.254.169.254/latest/meta-data/instance-id)
    AZ=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
      http://169.254.169.254/latest/meta-data/placement/availability-zone)

    cat > /var/www/html/index.html << HTML
    <!DOCTYPE html>
    <html>
    <head><title>3-Tier App</title></head>
    <body style="font-family:sans-serif;text-align:center;padding:50px">
      <h1>&#x2705; 3-Tier AWS Infrastructure</h1>
      <p>Traffic reached the EC2 app server via the Application Load Balancer.</p>
      <hr/>
      <p><strong>Instance ID:</strong> $INSTANCE_ID</p>
      <p><strong>Availability Zone:</strong> $AZ</p>
      <p><em>Deployed with Terraform | Region: ap-south-1</em></p>
    </body>
    </html>
    HTML
  EOT
  )

  # Protect against accidental termination in production environments
  disable_api_termination = false # Set to true in production!

  tags = {
    Name = "${var.project_name}-${var.environment}-app-server"
    Role = "AppServer"
  }
}
