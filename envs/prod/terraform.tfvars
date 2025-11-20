# AWS Configuration
aws_region     = "us-east-1"
aws_profile    = "430058392142_AWSAdministratorAccess"
aws_account_id = 430058392142

# Project Configuration
project_name = "sentiment-tracker"
environment  = "prod"

# Platform State Configuration
platform_state_bucket = "terraform-state-ecs-landingzone"
platform_state_key    = "ecs-application-landingzone/terraform.tfstate"
platform_state_region = "us-east-1"

# Container Configuration
web_container_version      = "web-1.2.7"
api_container_version      = "api-1.2.7"
slackbot_container_version = "bot-1.2.7"
container_port             = 80
desired_count              = 2
cpu                        = 256
memory                     = 512

# Database Configuration
db_type     = "documentdb"
db_name     = "sentiment_tracker"
db_username = "appuser"

# Secrets Configuration
secrets_provider = "secretsmanager"

nextauth_secret      = "nextauth_secret-afm0R6"
google_client_id     = "google_client_id-lgKg9M"
google_client_secret = "google_client_secret-mdsJbn"
slack_bot_token      = "slack_bot_token-7LRko6"
slack_app_token      = "slack_app_token-JHlpXq"
encryption_key       = "db_encryption_key-G30Zda"

# Route53 and Certificate
host        = "*.sentiment.liatr.io"
domain_name = "sentiment.liatr.io"
comment     = "Sentiment Tracker Prod hosted zone"
docs_target = "liatrio.github.io"

force_destroy = false

# Database Configuration
deletion_protection = true

# Tags
tags = {
  Environment = "prod"
  Project     = "sentiment-tracker"
  ManagedBy   = "terraform"
}
