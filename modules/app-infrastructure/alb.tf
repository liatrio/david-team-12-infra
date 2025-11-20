resource "aws_lb" "this" {
  name                       = "${var.project_name}-alb-${var.environment}"
  load_balancer_type         = "application"
  internal                   = false
  security_groups            = [aws_security_group.alb.id]
  subnets                    = local.public_subnet_ids
  enable_deletion_protection = false
  tags = {
    Name        = "${var.project_name}-alb-${var.environment}"
    Project     = var.project_name
    Environment = var.environment
  }
}

resource "aws_lb_target_group" "services" {
  for_each    = { for k, v in local.services : k => v if v.attach_alb }
  name        = "${each.value.name}-${var.environment}"
  port        = each.value.container_port
  protocol    = "HTTP"
  vpc_id      = local.vpc_id
  target_type = "ip"

  health_check {
    path                = each.key == "api" ? "/health" : "/"
    matcher             = "200-399"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = {
    Name        = "${each.value.name}-tg-${var.environment}"
    Project     = var.project_name
    Service     = each.value.name
    Environment = var.environment
  }
}

# HTTPS Listener (primary)
resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.this.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = aws_acm_certificate.sentiment_cert.arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.services["webapp"].arn
  }

  depends_on = [aws_acm_certificate_validation.sentiment_cert]
}

# HTTP Listener (redirect to HTTPS)
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"
    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

# HTTPS Listener Rules
# Route /health to FastAPI
resource "aws_lb_listener_rule" "api_health_https" {
  listener_arn = aws_lb_listener.https.arn
  priority     = 40

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.services["api"].arn
  }

  condition {
    path_pattern {
      values = ["/health"]
    }
  }
}

# Route Next.js auth routes to webapp (higher priority)
resource "aws_lb_listener_rule" "nextjs_api_https" {
  listener_arn = aws_lb_listener.https.arn
  priority     = 50

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.services["webapp"].arn
  }

  condition {
    path_pattern {
      values = ["/api/auth/*"]
    }
  }
}

# Route all other /api/* to FastAPI (lower priority)
resource "aws_lb_listener_rule" "api_https" {
  listener_arn = aws_lb_listener.https.arn
  priority     = 100

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.services["api"].arn
  }

  condition {
    path_pattern {
      values = ["/api/*"]
    }
  }
}