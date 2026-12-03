variable "project_name" {
  type        = string
  description = "Project name used for tagging and prefixing"
}

variable "environment" {
  type        = string
  description = "Environment name (dev, staging, prod)"
}

variable "aws_region" {
  type        = string
  description = "AWS Region"
  default     = "us-east-1"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC"
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  type        = list(string)
  description = "List of Availability Zones to deploy subnets into"
  default     = ["us-east-1a", "us-east-1b"]
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "CIDRs for public subnets (ALB & NAT Gateways)"
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "app_subnet_cidrs" {
  type        = list(string)
  description = "CIDRs for private application subnets (ECS Fargate)"
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "db_subnet_cidrs" {
  type        = list(string)
  description = "CIDRs for private database subnets (Aurora MySQL)"
  default     = ["10.0.21.0/24", "10.0.22.0/24"]
}

variable "single_nat_gateway" {
  type        = bool
  description = "Set to true to share one NAT gateway across AZs (cost saving in dev/staging), or false for multi-AZ NAT high availability (prod)"
  default     = true
}

variable "tags" {
  type        = map(string)
  description = "Tags to attach to resources"
  default     = {}
}
