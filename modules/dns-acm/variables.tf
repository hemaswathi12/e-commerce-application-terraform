variable "project_name" {
  type        = string
  description = "Project name"
}

variable "environment" {
  type        = string
  description = "Environment name (dev, staging, prod)"
}

variable "domain_name" {
  type        = string
  description = "Apex domain name (e.g. hemaswathi.xyz)"
  default     = "hemaswathi.xyz"
}

variable "api_subdomain" {
  type        = string
  description = "API domain name (e.g. api.hemaswathi.xyz)"
  default     = "api.hemaswathi.xyz"
}

variable "alb_dns_name" {
  type        = string
  description = "ALB DNS Name to alias"
}

variable "alb_zone_id" {
  type        = string
  description = "ALB Hosted Zone ID"
}

variable "tags" {
  type        = map(string)
  description = "Tags to attach to resources"
  default     = {}
}
