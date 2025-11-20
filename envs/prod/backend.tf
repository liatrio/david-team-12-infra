terraform {
  backend "s3" {
    bucket         = "terraform-state-ecs-landingzone"
    key            = "apps/sentiment-tracker/prod/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-state-lock"
    encrypt        = true
    profile        = "430058392142_AWSAdministratorAccess"
  }
}
