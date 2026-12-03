variable "project_name" {
  type        = string
  description = "Project name"
  default     = "ecommerce"
}

variable "environment" {
  type        = string
  description = "Environment name"
  default     = "dev"
}

variable "aws_region" {
  type        = string
  description = "AWS Region"
  default     = "us-west-1"
}

variable "vpc_cidr" {
  type        = string
  description = "VPC CIDR block"
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  type        = list(string)
  description = "Availability zones"
  default     = ["us-west-1a", "us-west-1c"]
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "Public subnet CIDRs"
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "app_subnet_cidrs" {
  type        = list(string)
  description = "Private app subnet CIDRs"
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "db_subnet_cidrs" {
  type        = list(string)
  description = "Private DB subnet CIDRs"
  default     = ["10.0.21.0/24", "10.0.22.0/24"]
}

variable "domain_name" {
  type        = string
  description = "Apex domain name"
  default     = "hemaswathi.xyz"
}

variable "api_subdomain" {
  type        = string
  description = "API domain name"
  default     = "api.hemaswathi.xyz"
}

variable "database_name" {
  type        = string
  description = "Aurora database name"
  default     = "ecommerce_db"
}

variable "db_username" {
  type        = string
  description = "Aurora master database username"
  default     = "admin"
}

variable "common_tags" {
  type        = map(string)
  description = "Mandatory common tags applied to every AWS resource"
  default = {
    Environment = "POC"
    owner       = "hemaswathi.s@cloudjournee.com"
    Project     = "E-Commerce Application Modernization"
    Team        = "Migration and Modernization"
    ManagedBy   = "Terraform"
  }
}

variable "github_access_token" {
  description = "GitHub token for private AWS Amplify repository access"
  type        = string
  sensitive   = true
  nullable    = false
}

variable "create_oidc_provider" {
  type        = bool
  description = "Whether to create the GitHub OIDC provider in IAM (set false if already created in AWS account)"
  default     = false
}

variable "existing_oidc_provider_arn" {
  type        = string
  description = "ARN of existing GitHub OIDC provider when create_oidc_provider is false"
  default     = "arn:aws:iam::811046140019:oidc-provider/token.actions.githubusercontent.com"
}

