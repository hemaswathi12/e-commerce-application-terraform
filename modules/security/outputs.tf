output "alb_security_group_id" {
  description = "Security Group ID of the ALB"
  value       = aws_security_group.alb.id
}

output "ecs_tasks_security_group_id" {
  description = "Security Group ID for ECS Tasks"
  value       = aws_security_group.ecs_tasks.id
}

output "aurora_security_group_id" {
  description = "Security Group ID for Aurora MySQL cluster"
  value       = aws_security_group.aurora.id
}
