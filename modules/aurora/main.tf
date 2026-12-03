# ---------------------------------------------------------------------------------------------------------------------
# AURORA DB SUBNET GROUP
# Spans private database subnets across at least 2 Availability Zones
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_db_subnet_group" "aurora" {
  name        = "${var.project_name}-${var.environment}-aurora-subnet-group"
  description = "Database subnet group for Aurora MySQL spanning multiple AZs"
  subnet_ids  = var.database_subnet_ids

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-aurora-subnet-group"
  })
}

# ---------------------------------------------------------------------------------------------------------------------
# AURORA MYSQL CLUSTER PARAMETER GROUP
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_rds_cluster_parameter_group" "aurora" {
  name        = "${var.project_name}-${var.environment}-aurora-cluster-pg"
  family      = "aurora-mysql8.0"
  description = "Aurora MySQL 8.0 cluster parameter group"

  parameter {
    name  = "character_set_server"
    value = "utf8mb4"
  }

  parameter {
    name  = "collation_server"
    value = "utf8mb4_unicode_ci"
  }

  tags = var.tags
}

# ---------------------------------------------------------------------------------------------------------------------
# AURORA MYSQL CLUSTER
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_rds_cluster" "aurora" {
  cluster_identifier              = "${var.project_name}-${var.environment}-aurora-cluster"
  engine                          = "aurora-mysql"
  engine_version                  = var.engine_version
  database_name                   = var.database_name
  master_username                 = var.master_username
  master_password                 = var.master_password
  db_subnet_group_name            = aws_db_subnet_group.aurora.name
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.aurora.name
  vpc_security_group_ids          = [var.security_group_id]

  storage_encrypted         = true
  kms_key_id                = var.kms_key_arn
  deletion_protection       = var.deletion_protection
  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = var.skip_final_snapshot ? null : "${var.project_name}-${var.environment}-final-snapshot"

  backup_retention_period      = var.backup_retention_period
  preferred_backup_window      = "03:00-04:00"
  preferred_maintenance_window = "Sun:04:30-Sun:05:30"

  enabled_cloudwatch_logs_exports = ["error", "general", "slowquery"]

  lifecycle {
    ignore_changes = [
      master_password, # Managed via AWS Secrets Manager post-bootstrap
      availability_zones
    ]
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-aurora-cluster"
  })
}

# ---------------------------------------------------------------------------------------------------------------------
# AURORA CLUSTER INSTANCES
# 1 Primary Writer + (count.index > 0) Read Replicas
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_rds_cluster_instance" "aurora_instances" {
  count                = var.cluster_instance_count
  identifier           = "${var.project_name}-${var.environment}-aurora-node-${count.index + 1}"
  cluster_identifier   = aws_rds_cluster.aurora.id
  instance_class       = var.instance_class
  engine               = aws_rds_cluster.aurora.engine
  engine_version       = aws_rds_cluster.aurora.engine_version
  db_subnet_group_name = aws_db_subnet_group.aurora.name
  publicly_accessible  = false # Strict compliance: never accessible from internet

  auto_minor_version_upgrade   = true
  performance_insights_enabled = var.enable_performance_insights

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-aurora-node-${count.index + 1}"
    Role = count.index == 0 ? "Primary" : "Replica"
  })
}
