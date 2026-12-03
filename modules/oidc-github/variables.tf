variable "project_name" {
  type        = string
  description = "Project name"
}

variable "environment" {
  type        = string
  description = "Environment name (dev, staging, prod)"
}

variable "github_backend_repo" {
  type        = string
  description = "GitHub org/repo for backend (e.g. hemaswathi12/e-commerce-application-modernization-Backend)"
  default     = "hemaswathi12/e-commerce-application-modernization-Backend"
}

variable "github_frontend_repo" {
  type        = string
  description = "GitHub org/repo for frontend"
  default     = "hemaswathi12/e-commerce-application-modernization-Frontend"
}

variable "create_oidc_provider" {
  type        = bool
  description = "Whether to create the GitHub OIDC provider resource in IAM (set false if already exists in AWS account)"
  default     = true
}

variable "existing_oidc_provider_arn" {
  type        = string
  description = "ARN of existing GitHub OIDC provider if create_oidc_provider is false"
  default     = null
}

variable "ecr_repository_arns" {
  type        = list(string)
  description = "List of ECR repository ARNs that GitHub Actions is permitted to push to"
}

variable "ecs_task_execution_role_arn" {
  type        = string
  description = "Task execution role ARN for iam:PassRole permission"
}

variable "ecs_task_role_arn" {
  type        = string
  description = "Task role ARN for iam:PassRole permission"
}

variable "tags" {
  type        = map(string)
  description = "Tags to attach to resources"
  default     = {}
}
