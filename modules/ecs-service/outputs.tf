output "service_name" {
  description = "Name of the ECS service"
  value       = aws_ecs_service.service.name
}

output "service_id" {
  description = "ID of the ECS service"
  value       = aws_ecs_service.service.id
}

output "log_group_name" {
  description = "CloudWatch log group name for the service"
  value       = aws_cloudwatch_log_group.service.name
}
