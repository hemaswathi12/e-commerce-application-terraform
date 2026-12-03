terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.40"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = var.common_tags
  }
}

variable "common_tags" {
  type        = map(string)
  description = "Mandatory tags applied to every AWS resource"
  default = {
    Environment = "POC"
    owner       = "hemaswathi.s@cloudjournee.com"
    Project     = "E-Commerce Application Modernization"
    Team        = "Migration and Modernization"
    ManagedBy   = "Terraform"
  }
}

variable "aws_region" {
  type        = string
  description = "AWS region for Terraform state storage"
  default     = "us-west-1"
}

variable "state_bucket_name" {
  type        = string
  description = "Globally unique name for the Terraform S3 state bucket"
  default     = "hemaswathi-ecommerce-tfstate"
}

variable "dynamodb_table_name" {
  type        = string
  description = "Name of the DynamoDB table for state locking"
  default     = "hemaswathi-ecommerce-tflocks"
}

# ---------------------------------------------------------------------------------------------------------------------
# S3 BUCKET FOR TERRAFORM STATE
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_s3_bucket" "state" {
  bucket        = var.state_bucket_name
  force_destroy = false

  tags = {
    Name = var.state_bucket_name
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "state" {
  bucket = aws_s3_bucket.state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "state" {
  bucket = aws_s3_bucket.state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# ---------------------------------------------------------------------------------------------------------------------
# DYNAMODB TABLE FOR STATE LOCKING
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_dynamodb_table" "locks" {
  name         = var.dynamodb_table_name
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  point_in_time_recovery {
    enabled = true
  }

  tags = {
    Name = var.dynamodb_table_name
  }

  lifecycle {
    prevent_destroy = true
  }
}

output "s3_bucket_name" {
  description = "Terraform remote state S3 bucket name"
  value       = aws_s3_bucket.state.id
}

output "dynamodb_table_name" {
  description = "Terraform state lock DynamoDB table name"
  value       = aws_dynamodb_table.locks.id
}
