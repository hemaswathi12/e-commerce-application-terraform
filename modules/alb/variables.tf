variable "project_name" {
  type        = string
  description = "Project name"
}

variable "environment" {
  type        = string
  description = "Environment name (dev, staging, prod)"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID where target groups are created"
}

variable "public_subnet_ids" {
  type        = list(string)
  description = "Public subnet IDs where ALB is deployed"
}

variable "security_group_id" {
  type        = string
  description = "Security Group ID for the ALB"
}

variable "certificate_arn" {
  type        = string
  description = "ACM Certificate ARN for the HTTPS listener"
}

variable "enable_deletion_protection" {
  type        = bool
  description = "Enable ALB deletion protection (recommended for prod)"
  default     = false
}

variable "tags" {
  type        = map(string)
  description = "Tags to attach to resources"
  default     = {}
}
