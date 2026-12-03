# ---------------------------------------------------------------------------------------------------------------------
# ECS CLUSTER WITH FARGATE CAPACITY PROVIDERS
# ---------------------------------------------------------------------------------------------------------------------

terraform {
  required_providers {
    aws = {
      source                = "hashicorp/aws"
      configuration_aliases = [aws.untagged]
    }
  }
}

resource "aws_ecs_cluster" "main" {
  name = "${var.project_name}-${var.environment}-cluster"

  setting {
    name  = "containerInsights"
    value = "enabled"
  }
}

resource "aws_ecs_cluster_capacity_providers" "main" {
  cluster_name = aws_ecs_cluster.main.name

  capacity_providers = ["FARGATE", "FARGATE_SPOT"]

  default_capacity_provider_strategy {
    capacity_provider = var.environment == "prod" ? "FARGATE" : "FARGATE_SPOT"
    weight            = 100
    base              = 1
  }
}

# ---------------------------------------------------------------------------------------------------------------------
# SHARED IAM ROLES FOR ECS TASKS
# All IAM resources use the untagged provider to avoid inherited default tags.
# ---------------------------------------------------------------------------------------------------------------------

# ECS Task Execution Role
resource "aws_iam_role" "task_execution" {
  provider = aws.untagged

  name = "${var.project_name}-${var.environment}-ecs-task-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })
}

# Attach the standard AWS-managed ECS task execution policy
resource "aws_iam_role_policy_attachment" "task_execution_standard" {
  provider = aws.untagged

  role       = aws_iam_role.task_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# Custom policy to retrieve application and database secrets
resource "aws_iam_policy" "task_execution_secrets" {
  provider = aws.untagged

  name        = "${var.project_name}-${var.environment}-ecs-execution-secrets-policy"
  description = "Allows ECS execution role to get secret values from Secrets Manager"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "kms:Decrypt"
        ]
        Resource = "*"
      }
    ]
  })
}

# Attach the custom secrets policy to the execution role
resource "aws_iam_role_policy_attachment" "task_execution_secrets" {
  provider = aws.untagged

  role       = aws_iam_role.task_execution.name
  policy_arn = aws_iam_policy.task_execution_secrets.arn
}

# ECS Task Role
resource "aws_iam_role" "task" {
  provider = aws.untagged

  name = "${var.project_name}-${var.environment}-ecs-task-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })
}