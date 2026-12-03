variable "project_name" {
  type        = string
  description = "Project name"
}

variable "environment" {
  type        = string
  description = "Environment name (dev, staging, prod)"
}

variable "repository_url" {
  type        = string
  description = "GitHub repository URL for Frontend"
  default     = "https://github.com/hemaswathi12/e-commerce-application-modernization-Frontend"
}

variable "branch_name" {
  type        = string
  description = "Git branch to build"
  default     = "develop"
}

variable "api_base_url" {
  type        = string
  description = "Backend API URL injected into Vite environment"
  default     = "https://api.hemaswathi.xyz"
}

variable "domain_name" {
  type        = string
  description = "Custom domain for the frontend"
  default     = "hemaswathi.xyz"
}

variable "enable_custom_domain" {
  type        = bool
  description = "Whether to configure custom domain association in Amplify"
  default     = true
}

variable "tags" {
  type        = map(string)
  description = "Tags to attach to resources"
  default     = {}
}

variable "github_access_token" {
  description = "GitHub token used to connect the private Amplify repository"
  type        = string
  sensitive   = true
  nullable    = false
}
