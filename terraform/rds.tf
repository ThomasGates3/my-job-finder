# RDS Security Group
resource "aws_security_group" "rds" {
  count       = var.enable_rds ? 1 : 0
  name        = "${local.project_name}-rds-sg"
  description = "Security group for RDS PostgreSQL"
  vpc_id      = data.aws_vpc.default.id

  # Allow inbound PostgreSQL from Lambda
  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = var.enable_lambda ? [aws_security_group.lambda[0].id] : []
    description     = "PostgreSQL from Lambda"
  }

  # Allow inbound from local machine (for development)
  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # Should be restricted to your IP in production
    description = "PostgreSQL from anywhere (dev)"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    local.common_tags,
    { Name = "${local.project_name}-rds-sg" }
  )
}

# RDS Parameter Group
resource "aws_db_parameter_group" "main" {
  count       = var.enable_rds ? 1 : 0
  name        = "${local.project_name}-pg13"
  family      = "postgres13"
  description = "PostgreSQL parameter group for ${var.project_name}"

  parameter {
    name  = "log_connections"
    value = "1"
  }

  parameter {
    name  = "log_disconnections"
    value = "1"
  }

  tags = merge(
    local.common_tags,
    { Name = "${local.project_name}-pg-params" }
  )
}

# RDS Subnet Group
resource "aws_db_subnet_group" "main" {
  count           = var.enable_rds ? 1 : 0
  name            = "${local.project_name}-db-subnet"
  subnet_ids      = data.aws_subnets.default.ids
  description     = "Subnet group for RDS"

  tags = merge(
    local.common_tags,
    { Name = "${local.project_name}-db-subnet" }
  )
}

# RDS PostgreSQL Instance (Cost-optimized: t3.micro, pause-capable)
resource "aws_db_instance" "main" {
  count                   = var.enable_rds ? 1 : 0
  identifier              = "${local.project_name}-db"
  engine                  = "postgres"
  engine_version          = "13.13"
  instance_class          = var.db_instance_class
  allocated_storage       = var.db_allocated_storage
  storage_type            = "gp3"
  storage_encrypted       = true
  multi_az                = false  # Single AZ for cost optimization

  db_name                 = "my_job_finder"
  username                = var.db_master_username
  password                = var.db_master_password
  port                    = 5432

  db_subnet_group_name            = aws_db_subnet_group.main[0].name
  parameter_group_name            = aws_db_parameter_group.main[0].name
  vpc_security_group_ids          = [aws_security_group.rds[0].id]

  # Backup configuration
  backup_retention_period         = var.db_backup_retention
  backup_window                   = "03:00-04:00"
  maintenance_window              = "mon:04:00-mon:05:00"
  skip_final_snapshot             = var.db_skip_final_snapshot
  final_snapshot_identifier       = var.db_final_snapshot_name
  final_snapshot_identifier_prefix = "${local.project_name}-final"

  # Enable deletion protection in production
  deletion_protection             = var.environment == "prod" ? true : false

  # Enable enhanced monitoring (optional, costs extra)
  enabled_cloudwatch_logs_exports = ["postgresql"]

  # Performance Insights (optional, costs extra)
  performance_insights_enabled = false

  # IAM Database Authentication
  iam_database_authentication_enabled = true

  # Automatic minor version upgrade
  auto_minor_version_upgrade = true

  # Enable pause/resume for cost savings
  max_allocated_storage = var.db_allocated_storage * 2  # Allow auto-scaling

  depends_on = [aws_security_group.rds]

  tags = merge(
    local.common_tags,
    { Name = "${local.project_name}-db" }
  )

  lifecycle {
    ignore_changes = [password]  # Prevent accidental password changes
  }
}

# CloudWatch Alarm for RDS CPU
resource "aws_cloudwatch_metric_alarm" "rds_cpu" {
  count               = var.enable_rds ? 1 : 0
  alarm_name          = "${local.project_name}-rds-high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = "300"
  statistic           = "Average"
  threshold           = "80"
  alarm_description   = "Alert when RDS CPU is high"
  treat_missing_data  = "notBreaching"

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.main[0].id
  }

  tags = local.common_tags
}

# CloudWatch Alarm for RDS Free Storage Space
resource "aws_cloudwatch_metric_alarm" "rds_storage" {
  count               = var.enable_rds ? 1 : 0
  alarm_name          = "${local.project_name}-rds-low-storage"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "FreeStorageSpace"
  namespace           = "AWS/RDS"
  period              = "300"
  statistic           = "Average"
  threshold           = "1073741824"  # 1 GB
  alarm_description   = "Alert when RDS free storage is low"
  treat_missing_data  = "notBreaching"

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.main[0].id
  }

  tags = local.common_tags
}

# Data source for default VPC
data "aws_vpc" "default" {
  default = true
}

# Data source for default subnets
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}
