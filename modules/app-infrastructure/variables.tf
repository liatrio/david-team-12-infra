variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "aws_account_id" {
  type = string
}

variable "aws_profile" {
  type    = string
  default = null
}

variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "platform_state_bucket" {
  type = string
}

variable "platform_state_key" {
  type = string
}

variable "platform_state_region" {
  type = string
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
  type    = number
  default = 80
}

variable "desired_count" {
  type    = number
  default = 2
}

variable "cpu" {
  type    = number
  default = 256
}

variable "memory" {
  type    = number
  default = 512
}

variable "db_name" {
  type    = string
  default = "sentiment-tracker"
}

variable "db_username" {
  type    = string
  default = "appuser"
}

variable "secrets_provider" {
  description = "ssm|secretsmanager"
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "host" {
  type    = string
  default = "*.sentiment.liatr.io"
}

variable "domain_name" {
  description = "The domain name for the hosted zone"
  type        = string
}

variable "comment" {
  description = "A comment for the hosted zone"
  type        = string
  default     = "Managed by Terraform"
}

variable "force_destroy" {
  description = "Whether to destroy all records in the zone when deleting the zone"
  type        = bool
  default     = false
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
  default     = false
}

variable "docs_target" {
  description = "Target for docs.sentiment.liatr.io CNAME record (e.g., GitHub Pages, Vercel). Leave empty to skip creating docs record."
  type        = string
  default     = ""
}