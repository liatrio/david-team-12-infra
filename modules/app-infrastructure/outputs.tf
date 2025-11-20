output "container_images" {
  value = {
    for k, v in local.services : k => v.image
  }
  description = "Container images for each service"
}

output "ecs_service_names" {
  value = {
    for k, v in aws_ecs_service.services : k => v.name
  }
  description = "ECS service names for each service"
}

output "task_role_arn" {
  value       = aws_iam_role.task.arn
  description = "IAM role ARN for ECS tasks"
}

output "execution_role_arn" {
  value       = aws_iam_role.execution.arn
  description = "IAM role ARN for ECS task execution"
}

output "alb_dns_name" {
  value       = aws_lb.this.dns_name
  description = "DNS name of the Application Load Balancer"
}

output "target_group_arns" {
  value = {
    for k, v in aws_lb_target_group.services : k => v.arn
  }
  description = "Target group ARNs for each service"
}

output "docdb_endpoint" {
  value       = aws_docdb_cluster.this.endpoint
  description = "DocumentDB cluster endpoint"
}

output "ecr_repository_url" {
  value       = aws_ecr_repository.this.repository_url
  description = "ECR repository URL"
}
