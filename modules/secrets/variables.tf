variable "project_name" {
  type        = string
  description = "Project name"
}

variable "environment" {
  type        = string
  description = "Environment name (dev, staging, prod)"
}

variable "db_username" {
  type        = string
  description = "Aurora master database username"
  default     = "admin"
}

variable "tags" {
  type        = map(string)
  description = "Tags to attach to resources"
  default     = {}
}
