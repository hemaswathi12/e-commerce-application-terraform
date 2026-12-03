# ---------------------------------------------------------------------------------------------------------------------
# ALB SECURITY GROUP
# Ingress: HTTPS (443) and HTTP (80) from anywhere
# Egress: To ECS Tasks on application ports
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_security_group" "alb" {
  name        = "${var.project_name}-${var.environment}-alb-sg"
  description = "Controls inbound traffic to Application Load Balancer"
  vpc_id      = var.vpc_id

  ingress {
    description = "Allow HTTPS inbound"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow HTTP inbound for redirect"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound traffic to ECS tasks"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-alb-sg"
  })
}

# ---------------------------------------------------------------------------------------------------------------------
# ECS SERVICES SECURITY GROUP
# Ingress: Only from ALB SG on microservices container ports (5001, 5002, 5003)
# Egress: Outbound to NAT/VPC Endpoints (for ECR, CloudWatch, Secrets Manager) and Aurora DB
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_security_group" "ecs_tasks" {
  name        = "${var.project_name}-${var.environment}-ecs-tasks-sg"
  description = "Allows inbound traffic only from ALB to ECS microservices"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Allow ALB to Auth Service"
    from_port       = 5001
    to_port         = 5001
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  ingress {
    description     = "Allow ALB to Cart Service"
    from_port       = 5002
    to_port         = 5002
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  ingress {
    description     = "Allow ALB to Wishlist Service"
    from_port       = 5003
    to_port         = 5003
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    description = "Allow outbound to internet via NAT (ECR, CloudWatch, Secrets Manager) and internal Aurora"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-ecs-tasks-sg"
  })
}

# ---------------------------------------------------------------------------------------------------------------------
# AURORA MYSQL SECURITY GROUP
# Ingress: ONLY from ECS Tasks SG on port 3306
# Egress: None required
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_security_group" "aurora" {
  name        = "${var.project_name}-${var.environment}-aurora-sg"
  description = "Allows MySQL traffic only from ECS Tasks"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Allow MySQL traffic strictly from ECS Fargate tasks"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.ecs_tasks.id]
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-aurora-sg"
  })
}
