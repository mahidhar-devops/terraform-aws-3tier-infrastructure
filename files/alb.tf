# ============================================================
# alb.tf
# Creates the Application Load Balancer (ALB) and its components.
#
# Resources created:
#   aws_lb              — The ALB itself (internet-facing, in public subnets)
#   aws_lb_target_group — Defines where the ALB sends traffic (EC2 port 80)
#   aws_lb_listener     — Listens on port 80 and forwards to target group
#   aws_lb_target_group_attachment — Registers EC2 with the target group
#
# Traffic flow:
#   Internet → ALB (port 80) → Listener → Target Group → EC2 (port 80)
# ============================================================

# --- Application Load Balancer ---
resource "aws_lb" "main" {
  name               = var.alb_name
  internal           = false        # false = internet-facing (public)
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]

  # ALB spans both public subnets across two AZs for high availability
  subnets = [
    aws_subnet.public_1.id,
    aws_subnet.public_2.id
  ]

  enable_deletion_protection = false # Set to true in production!

  tags = {
    Name = "${var.project_name}-${var.environment}-alb"
  }
}

# --- Target Group ---
# Defines the pool of EC2 instances that the ALB routes traffic to.
# Health checks confirm each instance is healthy before sending traffic.
resource "aws_lb_target_group" "app" {
  name     = "${var.project_name}-${var.environment}-tg"
  port     = var.target_group_port
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id

  health_check {
    enabled             = true
    path                = var.health_check_path
    port                = "traffic-port"
    protocol            = "HTTP"
    healthy_threshold   = 2   # 2 consecutive successes → healthy
    unhealthy_threshold = 3   # 3 consecutive failures → unhealthy
    timeout             = 5   # seconds to wait for a health check response
    interval            = 30  # seconds between health checks
    matcher             = "200-299"
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-tg"
  }
}

# --- Listener ---
# The ALB listens on port 80. All incoming HTTP requests are forwarded
# to the target group (which contains the EC2 instances).
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}

# --- Target Group Attachment ---
# Registers the EC2 app server with the target group so the ALB
# knows to send traffic to it.
resource "aws_lb_target_group_attachment" "app" {
  target_group_arn = aws_lb_target_group.app.arn
  target_id        = aws_instance.app_server.id
  port             = var.target_group_port
}
