resource "aws_security_group" "alb" {
  name        = "${var.project_name}-alb-${var.environment}"
  description = "ALB SG"
  vpc_id      = local.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project_name}-alb-sg-${var.environment}"
    Project     = var.project_name
    Environment = var.environment
  }
}

# API Security Group - receives traffic from ALB and can access DocumentDB
resource "aws_security_group" "api" {
  name        = "${var.project_name}-api-${var.environment}"
  description = "API service security group"
  vpc_id      = local.vpc_id

  # Allow traffic from ALB on API port
  ingress {
    from_port       = 8000
    to_port         = 8000
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project_name}-api-sg-${var.environment}"
    Project     = var.project_name
    Environment = var.environment
  }
}

# Webapp Security Group - receives traffic from ALB
resource "aws_security_group" "webapp" {
  name        = "${var.project_name}-webapp-${var.environment}"
  description = "Webapp service security group"
  vpc_id      = local.vpc_id

  # Allow traffic from ALB on webapp port
  ingress {
    from_port       = 3000
    to_port         = 3000
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project_name}-webapp-sg-${var.environment}"
    Project     = var.project_name
    Environment = var.environment
  }
}

# Slackbot Security Group - no ALB access, only needs to access DocumentDB
resource "aws_security_group" "slackbot" {
  name        = "${var.project_name}-slackbot-${var.environment}"
  description = "Slackbot service security group"
  vpc_id      = local.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project_name}-slackbot-sg-${var.environment}"
    Project     = var.project_name
    Environment = var.environment
  }
}
