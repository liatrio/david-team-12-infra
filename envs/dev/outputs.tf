output "container_images" {
  description = "Container images for each service"
  value       = module.terraform_state.container_images
}

output "ecs_service_names" {
  description = "ECS service names for each service"
  value       = module.terraform_state.ecs_service_names
}

output "task_role_arn" {
  description = "IAM role ARN for ECS tasks"
  value       = module.terraform_state.task_role_arn
}

output "execution_role_arn" {
  description = "IAM role ARN for ECS task execution"
  value       = module.terraform_state.execution_role_arn
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = module.terraform_state.alb_dns_name
}

output "target_group_arns" {
  description = "Target group ARNs for each service"
  value       = module.terraform_state.target_group_arns
}

output "docdb_endpoint" {
  description = "DocumentDB cluster endpoint"
  value       = module.terraform_state.docdb_endpoint
  sensitive   = true
}

output "ecr_repository_url" {
  description = "ECR repository URL"
  value       = module.terraform_state.ecr_repository_url
}
