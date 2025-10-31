# AWS Secrets Manager Secret for Adzuna API credentials
resource "aws_secretsmanager_secret" "adzuna" {
  name                    = "${local.project_name}/adzuna-api"
  description             = "Adzuna API credentials for ${var.project_name}"
  recovery_window_in_days = 7

  tags = merge(
    local.common_tags,
    { Name = "${local.project_name}-adzuna-secret" }
  )
}

# Store Adzuna API credentials in Secrets Manager
resource "aws_secretsmanager_secret_version" "adzuna" {
  secret_id = aws_secretsmanager_secret.adzuna.id
  secret_string = jsonencode({
    app_id = var.adzuna_app_id
    api_key = var.adzuna_api_key
  })
}

# AWS Secrets Manager Secret for Database password
resource "aws_secretsmanager_secret" "db_password" {
  count                   = var.enable_rds ? 1 : 0
  name                    = "${local.project_name}/db-password"
  description             = "RDS master password for ${var.project_name}"
  recovery_window_in_days = 7

  tags = merge(
    local.common_tags,
    { Name = "${local.project_name}-db-password" }
  )
}

# Store database password
resource "aws_secretsmanager_secret_version" "db_password" {
  count           = var.enable_rds ? 1 : 0
  secret_id       = aws_secretsmanager_secret.db_password[0].id
  secret_string   = var.db_master_password
}

# CloudWatch Alarm for secret rotation
resource "aws_cloudwatch_event_rule" "secret_rotation" {
  name                = "${local.project_name}-secret-rotation-check"
  description         = "Check for secret rotation"
  schedule_expression = "rate(1 day)"
  is_enabled          = true

  tags = local.common_tags
}
