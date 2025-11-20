data "aws_iam_policy_document" "task_assume" {
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "task" {
  name                 = "${var.project_name}-task-${var.environment}"
  assume_role_policy   = data.aws_iam_policy_document.task_assume.json
  permissions_boundary = "arn:aws:iam::${var.aws_account_id}:policy/team-permissions-boundary-v1"
  tags = {
    Name        = "${var.project_name}-task-${var.environment}"
    Project     = var.project_name
    Environment = var.environment
  }
}

resource "aws_iam_role" "execution" {
  name                 = "${var.project_name}-exec-${var.environment}"
  assume_role_policy   = data.aws_iam_policy_document.task_assume.json
  permissions_boundary = "arn:aws:iam::${var.aws_account_id}:policy/team-permissions-boundary-v1"
  tags = {
    Name        = "${var.project_name}-exec-${var.environment}"
    Project     = var.project_name
    Environment = var.environment
  }
}

resource "aws_iam_role_policy_attachment" "exec_policy" {
  role       = aws_iam_role.execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# Policy to allow execution role to retrieve secrets
data "aws_iam_policy_document" "secrets_access" {
  # Secrets Manager permissions for project secrets
  statement {
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue"
    ]
    resources = [
      "arn:aws:secretsmanager:${var.aws_region}:*:secret:${local.secret_name_prefix}/*"
    ]
  }

  # Secrets Manager permissions for webapp secrets (NEXT_AUTH, Google OAuth)
  statement {
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue"
    ]
    resources = [
      "arn:aws:secretsmanager:${var.aws_region}:${var.aws_account_id}:secret:${var.project_name}/${var.environment}/nextuth_secret-*",
      "arn:aws:secretsmanager:${var.aws_region}:${var.aws_account_id}:secret:${var.project_name}/${var.environment}/google_client_id-*",
      "arn:aws:secretsmanager:${var.aws_region}:${var.aws_account_id}:secret:${var.project_name}/${var.environment}/google_client_secret-*"
    ]
  }

  # Secrets Manager permissions for slackbot secrets
  statement {
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue"
    ]
    resources = [
      "arn:aws:secretsmanager:${var.aws_region}:${var.aws_account_id}:secret:${var.project_name}/${var.environment}/slack_bot_token-*",
      "arn:aws:secretsmanager:${var.aws_region}:${var.aws_account_id}:secret:${var.project_name}/${var.environment}/slack_app_token-*"
    ]
  }

  # SSM Parameter Store permissions
  statement {
    effect = "Allow"
    actions = [
      "ssm:GetParameters",
      "ssm:GetParameter"
    ]
    resources = [
      "arn:aws:ssm:${var.aws_region}:*:parameter/${local.secret_name_prefix}/*"
    ]
  }
}

resource "aws_iam_policy" "secrets_access" {
  name        = "${var.project_name}-secrets-access-${var.environment}"
  description = "Allow ECS task execution role to retrieve secrets"
  policy      = data.aws_iam_policy_document.secrets_access.json
  tags = {
    Name        = "${var.project_name}-secrets-access-${var.environment}"
    Project     = var.project_name
    Environment = var.environment
  }
}

resource "aws_iam_role_policy_attachment" "task_secrets_access" {
  role       = aws_iam_role.task.name
  policy_arn = aws_iam_policy.secrets_access.arn
}

resource "aws_iam_role_policy_attachment" "execution_secrets_access" {
  role       = aws_iam_role.execution.name
  policy_arn = aws_iam_policy.secrets_access.arn
}

# Policy to allow ECS Exec (SSM Session Manager)
data "aws_iam_policy_document" "ecs_exec" {
  statement {
    effect = "Allow"
    actions = [
      "ssmmessages:CreateControlChannel",
      "ssmmessages:CreateDataChannel",
      "ssmmessages:OpenControlChannel",
      "ssmmessages:OpenDataChannel"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "ecs_exec" {
  name        = "${var.project_name}-ecs-exec-${var.environment}"
  description = "Allow ECS Exec to connect to containers via SSM"
  policy      = data.aws_iam_policy_document.ecs_exec.json
  tags = {
    Name        = "${var.project_name}-ecs-exec-${var.environment}"
    Project     = var.project_name
    Environment = var.environment
  }
}

resource "aws_iam_role_policy_attachment" "task_ecs_exec" {
  role       = aws_iam_role.task.name
  policy_arn = aws_iam_policy.ecs_exec.arn
}

resource "aws_iam_role_policy_attachment" "execution_ecs_exec" {
  role       = aws_iam_role.execution.name
  policy_arn = aws_iam_policy.ecs_exec.arn
}
