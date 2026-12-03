variable "project_name" {
  type        = string
  description = "Project name"
}

variable "environment" {
  type        = string
  description = "Environment name (dev, staging, prod)"
}

variable "database_name" {
  type        = string
  description = "Database name"
  default     = "ecommerce_db"
}

variable "master_username" {
  type        = string
  description = "Master username for Aurora"
  default     = "admin"
}

variable "master_password" {
  type        = string
  description = "Master password for Aurora"
  sensitive   = true
}

variable "engine_version" {
  type        = string
  description = "Aurora MySQL engine version"
  default     = "8.0.mysql_aurora.3.10.6"
}

variable "instance_class" {
  type        = string
  description = "Instance class for Aurora instances (e.g., db.t4g.medium for dev, db.r6g.large for prod)"
  default     = "db.t4g.medium"
}

variable "cluster_instance_count" {
  type        = number
  description = "Total number of Aurora instances (1 for single instance dev, 2+ for multi-AZ HA prod)"
  default     = 2
}

variable "database_subnet_ids" {
  type        = list(string)
  description = "Subnet IDs for Aurora DB subnet group"
}

variable "security_group_id" {
  type        = string
  description = "Security Group ID for Aurora MySQL"
}

variable "kms_key_arn" {
  type        = string
  description = "ARN of KMS key for storage encryption (optional, null uses default AWS managed key)"
  default     = null
}

variable "deletion_protection" {
  type        = bool
  description = "Enable deletion protection"
  default     = true
}

variable "skip_final_snapshot" {
  type        = bool
  description = "Whether to skip final snapshot before deleting"
  default     = false
}

variable "backup_retention_period" {
  type        = number
  description = "Days to retain automated backups"
  default     = 7
}

variable "enable_performance_insights" {
  type        = bool
  description = "Enable RDS Performance Insights"
  default     = true
}

variable "tags" {
  type        = map(string)
  description = "Tags to attach to resources"
  default     = {}
}
