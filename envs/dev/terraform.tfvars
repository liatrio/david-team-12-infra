# AWS Configuration
aws_region     = "us-east-1"
aws_profile    = "262938238710_AWSAdministratorAccess"
aws_account_id = 262938238710

# Project Configuration
project_name = "sentiment-tracker"
environment  = "dev"

# Platform State Configuration
platform_state_bucket = "terraform-state-ecs-landingzone-dev"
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

nextauth_secret      = "nextauth_secret-GgQKft"
google_client_id     = "google_client_id-ybSwrL"
google_client_secret = "google_client_secret-pI6OSo"
slack_bot_token      = "slack_bot_token-zYHZxH"
slack_app_token      = "slack_app_token-5Hdxcl"
encryption_key       = "encryption-key-HQDAfQ"

# Route53 and Certificate
host        = "dev.sentiment.liatr.io"
domain_name = "dev.sentiment.liatr.io"
comment     = "Sentiment Tracker Dev hosted zone"

force_destroy = false

# Database Configuration
deletion_protection = false

# Tags
tags = {
  Environment = "dev"
  Project     = "sentiment-tracker"
  ManagedBy   = "terraform"
}
