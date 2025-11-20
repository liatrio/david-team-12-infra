locals {
  secret_name_prefix = "${var.project_name}/${var.environment}"
}

# DocumentDB password - only alphanumeric characters (no special chars)
resource "random_password" "db" {
  length  = 20
  special = false
  upper   = true
  lower   = true
  numeric = true
}

resource "aws_secretsmanager_secret" "db" {
  count = var.secrets_provider == "secretsmanager" ? 1 : 0
  name  = "${local.secret_name_prefix}/db_password"
  tags = {
    Name        = "${var.project_name}-db-secret-${var.environment}"
    Project     = var.project_name
    Environment = var.environment
  }
}

resource "aws_secretsmanager_secret_version" "db" {
  count         = var.secrets_provider == "secretsmanager" ? 1 : 0
  secret_id     = aws_secretsmanager_secret.db[0].id
  secret_string = random_password.db.result
}

resource "aws_ssm_parameter" "db" {
  count = var.secrets_provider == "ssm" ? 1 : 0
  name  = "/${local.secret_name_prefix}/db_password"
  type  = "SecureString"
  value = random_password.db.result
  tags = {
    Name        = "${var.project_name}-db-ssm-${var.environment}"
    Project     = var.project_name
    Environment = var.environment
  }
}

# MongoDB URI secret for full connection string
resource "aws_secretsmanager_secret" "mongodb_uri" {
  count = var.secrets_provider == "secretsmanager" ? 1 : 0
  name  = "${local.secret_name_prefix}/mongodb_uri"
  tags = {
    Name        = "${var.project_name}-mongodb-uri-secret-${var.environment}"
    Project     = var.project_name
    Environment = var.environment
  }
}

resource "aws_secretsmanager_secret_version" "mongodb_uri" {
  count         = var.secrets_provider == "secretsmanager" ? 1 : 0
  secret_id     = aws_secretsmanager_secret.mongodb_uri[0].id
  secret_string = "mongodb://${var.db_username}:${random_password.db.result}@${aws_docdb_cluster.this.endpoint}:27017/${var.db_name}?tls=true&tlsCAFile=/app/global-bundle.pem&retryWrites=false"
}
