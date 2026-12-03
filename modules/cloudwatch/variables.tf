variable "project_name" {
  type        = string
  description = "Project name"
}

variable "environment" {
  type        = string
  description = "Environment name (dev, staging, prod)"
}

variable "alb_arn_suffix" {
  type        = string
  description = "ARN suffix of the ALB"
}

variable "aurora_cluster_id" {
  type        = string
  description = "Aurora Cluster identifier"
}

variable "tags" {
  type        = map(string)
  description = "Tags to attach to resources"
  default     = {}
}
