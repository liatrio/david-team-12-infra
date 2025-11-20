locals {
  services = {
    api = {
      name           = "sentiment-tracker-api"
      container_port = 8000
      cpu            = 256
      memory         = 512
      desired_count  = 2
      attach_alb     = true
      image          = "${var.aws_account_id}.dkr.ecr.${var.aws_region}.amazonaws.com/${var.project_name}:${var.api_container_version}"
    }
    slackbot = {
      name           = "sentiment-tracker-slackbot"
      container_port = 3000
      cpu            = 256
      memory         = 512
      desired_count  = 1
      attach_alb     = false
      image          = "${var.aws_account_id}.dkr.ecr.${var.aws_region}.amazonaws.com/${var.project_name}:${var.slackbot_container_version}"
    }
    webapp = {
      name           = "sentiment-tracker-webapp"
      container_port = 3000
      cpu            = 256
      memory         = 512
      desired_count  = 2
      attach_alb     = true
      image          = "${var.aws_account_id}.dkr.ecr.${var.aws_region}.amazonaws.com/${var.project_name}:${var.web_container_version}"
    }
  }
}

resource "aws_cloudwatch_log_group" "services" {
  for_each          = local.services
  name              = "/ecs/${each.value.name}/${var.environment}"
  retention_in_days = 14
  tags = {
    Name        = "${each.value.name}-logs-${var.environment}"
    Project     = var.project_name
    Environment = var.environment
  }
}

resource "aws_ecs_task_definition" "services" {
  for_each                 = local.services
  family                   = "${each.value.name}-${var.environment}"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = each.value.cpu
  memory                   = each.value.memory
  execution_role_arn       = aws_iam_role.execution.arn
  task_role_arn            = aws_iam_role.task.arn

  container_definitions = jsonencode([
    {
      name      = each.value.name
      image     = each.value.image
      essential = true
      portMappings = [{
        containerPort = each.value.container_port
        hostPort      = each.value.container_port
        protocol      = "tcp"
      }]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.services[each.key].name
          awslogs-region        = var.aws_region
          awslogs-stream-prefix = each.value.name
        }
      }
      environment = concat(
        [
          {
            name  = "SERVICE_NAME"
            value = each.value.name
          }
        ],
        # API-specific environment variables
        each.key == "api" ? [
          {
            name  = "MONGODB_DB_NAME"
            value = "sentiment_tracker"
          },
          {
            name  = "MONGODB_COLLECTION"
            value = "sentiment_submissions"
          }
        ] : [],
        # Webapp-specific environment variables
        each.key == "webapp" ? [
          {
            name  = "NEXTAUTH_URL"
            value = "https://${var.domain_name}"
          },
          {
            name  = "NEXT_PUBLIC_API_URL"
            value = "https://${var.domain_name}"
          },
          {
            name  = "API_BASE_URL"
            value = "https://${var.domain_name}"
          }
        ] : []
      )
      secrets = concat(
        # API secrets
        each.key == "api" ? [
          {
            name      = "MONGODB_URI"
            valueFrom = aws_secretsmanager_secret.mongodb_uri[0].arn
          },
          {
            name      = "ENCRYPTION_KEY"
            valueFrom = "arn:aws:secretsmanager:${var.aws_region}:${var.aws_account_id}:secret:${var.project_name}/${var.environment}/${var.encryption_key}"
          }
        ] : [],
        # Slackbot secrets
        each.key == "slackbot" ? [
          {
            name      = "SLACK_BOT_TOKEN"
            valueFrom = "arn:aws:secretsmanager:${var.aws_region}:${var.aws_account_id}:secret:${var.project_name}/${var.environment}/${var.slack_bot_token}"
          },
          {
            name      = "SLACK_APP_TOKEN"
            valueFrom = "arn:aws:secretsmanager:${var.aws_region}:${var.aws_account_id}:secret:${var.project_name}/${var.environment}/${var.slack_app_token}"
          },
          {
            name      = "MONGODB_URI"
            valueFrom = aws_secretsmanager_secret.mongodb_uri[0].arn
          },
          {
            name      = "ENCRYPTION_KEY"
            valueFrom = "arn:aws:secretsmanager:${var.aws_region}:${var.aws_account_id}:secret:${var.project_name}/${var.environment}/${var.encryption_key}"
          }
        ] : [],
        # Webapp secrets
        each.key == "webapp" ? [
          {
            name      = "NEXTAUTH_SECRET"
            valueFrom = "arn:aws:secretsmanager:${var.aws_region}:${var.aws_account_id}:secret:${var.project_name}/${var.environment}/${var.nextauth_secret}"
          },
          {
            name      = "GOOGLE_CLIENT_ID"
            valueFrom = "arn:aws:secretsmanager:${var.aws_region}:${var.aws_account_id}:secret:${var.project_name}/${var.environment}/${var.google_client_id}"
          },
          {
            name      = "GOOGLE_CLIENT_SECRET"
            valueFrom = "arn:aws:secretsmanager:${var.aws_region}:${var.aws_account_id}:secret:${var.project_name}/${var.environment}/${var.google_client_secret}"
          }
        ] : []
      )
    }
  ])

  tags = {
    Name        = "${each.value.name}-taskdef-${var.environment}"
    Project     = var.project_name
    Service     = each.value.name
    Environment = var.environment
  }
}

resource "aws_ecs_service" "services" {
  for_each               = local.services
  name                   = "${each.value.name}-${var.environment}"
  cluster                = local.ecs_cluster_name
  task_definition        = aws_ecs_task_definition.services[each.key].arn
  desired_count          = each.value.desired_count
  enable_execute_command = true

  network_configuration {
    subnets = local.private_subnet_ids
    security_groups = [
      each.key == "api" ? aws_security_group.api.id : (
        each.key == "webapp" ? aws_security_group.webapp.id : aws_security_group.slackbot.id
      )
    ]
    assign_public_ip = false
  }

  dynamic "load_balancer" {
    for_each = each.value.attach_alb ? [1] : []
    content {
      target_group_arn = aws_lb_target_group.services[each.key].arn
      container_name   = each.value.name
      container_port   = each.value.container_port
    }
  }

  capacity_provider_strategy {
    capacity_provider = "FARGATE"
    weight            = 1
  }
  capacity_provider_strategy {
    capacity_provider = "FARGATE_SPOT"
    weight            = 1
  }

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  propagate_tags = "SERVICE"
  tags = {
    Name        = "${each.value.name}-service-${var.environment}"
    Project     = var.project_name
    Service     = each.value.name
    Environment = var.environment
  }
}
