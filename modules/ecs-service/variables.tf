variable "project_name" {
  type        = string
  description = "Project name"
}

variable "environment" {
  type        = string
  description = "Environment name (dev, staging, prod)"
}

variable "aws_region" {
  type        = string
  description = "AWS region"
  default     = "us-east-1"
}

variable "service_name" {
  type        = string
  description = "Service name (e.g. auth-service, cart-service, wishlist-service)"
}

variable "cluster_id" {
  type        = string
  description = "ECS cluster ID"
}

variable "cluster_name" {
  type        = string
  description = "ECS cluster name"
}

variable "container_image" {
  type        = string
  description = "ECR image URI for the container"
}

variable "container_port" {
  type        = number
  description = "Port exposed by the container"
}

variable "cpu" {
  type        = number
  description = "Task CPU units (e.g. 256 = 0.25 vCPU)"
  default     = 256
}

variable "memory" {
  type        = number
  description = "Task Memory in MB (e.g. 512 = 0.5 GB)"
  default     = 512
}

variable "desired_count" {
  type        = number
  description = "Initial desired replica count"
  default     = 2
}

variable "task_execution_role_arn" {
  type        = string
  description = "Task execution role ARN"
}

variable "task_role_arn" {
  type        = string
  description = "Task role ARN"
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "List of private subnet IDs for ECS tasks"
}

variable "security_group_id" {
  type        = string
  description = "Security group ID for the ECS service"
}

variable "target_group_arn" {
  type        = string
  description = "ARN of the ALB Target Group for this service"
}

variable "environment_variables" {
  type = list(object({
    name  = string
    value = string
  }))
  description = "List of environment variables"
  default     = []
}

variable "secrets" {
  type = list(object({
    name      = string
    valueFrom = string
  }))
  description = "List of secrets from AWS Secrets Manager"
  default     = []
}

variable "log_retention_days" {
  type        = number
  description = "CloudWatch log retention in days"
  default     = 30
}

variable "enable_autoscaling" {
  type        = bool
  description = "Whether to enable target tracking autoscaling"
  default     = true
}

variable "min_capacity" {
  type        = number
  description = "Minimum task count for autoscaling"
  default     = 2
}

variable "max_capacity" {
  type        = number
  description = "Maximum task count for autoscaling"
  default     = 10
}

variable "cpu_target_utilization" {
  type        = number
  description = "Target average CPU utilization percentage"
  default     = 70.0
}

variable "tags" {
  type        = map(string)
  description = "Tags to attach to resources"
  default     = {}
}
