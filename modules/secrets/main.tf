
# ---------------------------------------------------------------------------------------------------------------------
# RANDOM SECURE DATABASE PASSWORD GENERATOR
# ---------------------------------------------------------------------------------------------------------------------
resource "random_password" "db_password" {
  length           = 24
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# ---------------------------------------------------------------------------------------------------------------------
# SECRETS MANAGER SECRET FOR DATABASE CREDENTIALS
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_secretsmanager_secret" "db_credentials" {
  name                    = "${var.project_name}/${var.environment}/database/credentials"
  description             = "Database master credentials for Aurora MySQL"
  recovery_window_in_days = 0

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-db-credentials"
  })
}

resource "aws_secretsmanager_secret_version" "db_credentials" {
  secret_id = aws_secretsmanager_secret.db_credentials.id
  secret_string = jsonencode({
    username = var.db_username
    password = random_password.db_password.result
    engine   = "mysql"
    port     = 3306
  })
}

# ---------------------------------------------------------------------------------------------------------------------
# SECRETS MANAGER SECRET FOR APPLICATION CONFIGURATION (JWT, APIs, etc.)
# DEV uses a new name because the original secret is scheduled for deletion.
# PROD retains its existing name.
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_secretsmanager_secret" "app_secrets" {
  name = var.environment == "dev" ? "${var.project_name}/${var.environment}/app/secrets-v2" : "${var.project_name}/${var.environment}/app/secrets"

  description = "Application secrets (JWT Secret, third-party API keys)"

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-app-secrets"
  })
}

resource "aws_secretsmanager_secret_version" "app_secrets" {
  secret_id = aws_secretsmanager_secret.app_secrets.id
  secret_string = jsonencode({
    JWT_SECRET = "CHANGE_ME_IN_PRODUCTION_VIA_AWS_CONSOLE_OR_CLI"
  })

  lifecycle {
    ignore_changes = [secret_string]
  }
}
