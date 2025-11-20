module "terraform_state" {
  source = "../../modules/app-infrastructure"

  project_name               = var.project_name
  environment                = var.environment
  platform_state_bucket      = var.platform_state_bucket
  platform_state_key         = var.platform_state_key
  platform_state_region      = var.platform_state_region
  web_container_version      = var.web_container_version
  api_container_version      = var.api_container_version
  slackbot_container_version = var.slackbot_container_version
  secrets_provider           = var.secrets_provider
  host                       = var.host
  domain_name                = var.domain_name
  comment                    = var.comment
  force_destroy              = var.force_destroy
  aws_account_id             = var.aws_account_id
  slack_bot_token            = var.slack_bot_token
  slack_app_token            = var.slack_app_token
  nextauth_secret            = var.nextauth_secret
  google_client_id           = var.google_client_id
  google_client_secret       = var.google_client_secret
  encryption_key             = var.encryption_key
  deletion_protection        = var.deletion_protection
  docs_target                = var.docs_target
}
