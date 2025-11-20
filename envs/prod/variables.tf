variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
}

variable "aws_account_id" {
  description = "AWS account ID"
  type        = number
}

variable "aws_profile" {
  description = "AWS CLI profile to use for authentication"
  type        = string
}

variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
}

variable "platform_state_bucket" {
  description = "S3 bucket name for platform remote state"
  type        = string
}

variable "platform_state_key" {
  description = "S3 key path for platform remote state"
  type        = string
}

variable "platform_state_region" {
  description = "AWS region where platform state is stored"
  type        = string
}

variable "web_container_version" {
  description = "Container image tag for web service"
  type        = string
}

variable "api_container_version" {
  description = "Container image tag for API service"
  type        = string
}

variable "slackbot_container_version" {
  description = "Container image tag for Slackbot service"
  type        = string
}

variable "container_port" {
  description = "Port number the container listens on"
  type        = number
}

variable "desired_count" {
  description = "Desired number of ECS task instances to run"
  type        = number
}

variable "cpu" {
  description = "CPU units for the ECS task (256, 512, 1024, etc.)"
  type        = number
}

variable "memory" {
  description = "Memory for the ECS task in MB (512, 1024, 2048, etc.)"
  type        = number
}

variable "db_type" {
  description = "none|dynamodb|rds|documentdb"
  type        = string
}

variable "db_name" {
  description = "Database name"
  type        = string
}

variable "db_username" {
  description = "Database master username"
  type        = string
}

variable "secrets_provider" {
  description = "ssm|secretsmanager"
  type        = string
}

variable "tags" {
  description = "Additional tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "host" {
  description = "Hostname for the application (e.g., app.example.com or *.example.com)"
  type        = string
}

variable "domain_name" {
  description = "The domain name for the hosted zone"
  type        = string
}

variable "comment" {
  description = "A comment for the hosted zone"
  type        = string
}

variable "force_destroy" {
  description = "Whether to destroy all records in the zone when deleting the zone"
  type        = bool
}

variable "slack_bot_token" {
  description = "Reference to Slack bot token secret"
  type        = string
}

variable "slack_app_token" {
  description = "Reference to Slack app token secret"
  type        = string
}

variable "nextauth_secret" {
  description = "Reference to NextAuth secret"
  type        = string
}

variable "google_client_id" {
  description = "Reference to Google client ID secret"
  type        = string
}

variable "google_client_secret" {
  description = "Reference to Google client secret secret"
  type        = string
}

variable "encryption_key" {
  description = "Reference to encryption key secret"
  type        = string
}

variable "deletion_protection" {
  description = "Whether to enable deletion protection for the DocumentDB cluster"
  type        = bool
}

variable "docs_target" {
  description = "Target for docs.sentiment.liatr.io CNAME record (e.g., GitHub Pages, Vercel). Leave empty to skip creating docs record."
  type        = string
  default     = ""
}
