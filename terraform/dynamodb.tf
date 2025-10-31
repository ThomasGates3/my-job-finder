# DynamoDB Table: Saved Jobs
resource "aws_dynamodb_table" "saved_jobs" {
  count           = var.enable_dynamodb ? 1 : 0
  name            = "${local.project_name}-saved-jobs"
  billing_mode    = var.dynamodb_billing_mode
  hash_key        = "user_id"
  range_key       = "job_id"

  attribute {
    name = "user_id"
    type = "S"
  }

  attribute {
    name = "job_id"
    type = "S"
  }

  attribute {
    name = "saved_at"
    type = "S"
  }

  # Global Secondary Index for queries by saved_at
  global_secondary_index {
    name            = "saved_at-index"
    hash_key        = "user_id"
    range_key       = "saved_at"
    projection_type = "ALL"

    write_capacity_units  = var.dynamodb_billing_mode == "PROVISIONED" ? 10 : null
    read_capacity_units   = var.dynamodb_billing_mode == "PROVISIONED" ? 10 : null
  }

  ttl {
    attribute_name = "expires_at"
    enabled        = false  # No automatic expiration for saved jobs
  }

  point_in_time_recovery {
    enabled = true
  }

  tags = merge(
    local.common_tags,
    { Name = "${local.project_name}-saved-jobs" }
  )
}

# DynamoDB Table: User Profiles
resource "aws_dynamodb_table" "user_profiles" {
  count           = var.enable_dynamodb ? 1 : 0
  name            = "${local.project_name}-user-profiles"
  billing_mode    = var.dynamodb_billing_mode
  hash_key        = "user_id"

  attribute {
    name = "user_id"
    type = "S"
  }

  attribute {
    name = "email"
    type = "S"
  }

  # Global Secondary Index for email lookups
  global_secondary_index {
    name            = "email-index"
    hash_key        = "email"
    projection_type = "ALL"

    write_capacity_units  = var.dynamodb_billing_mode == "PROVISIONED" ? 10 : null
    read_capacity_units   = var.dynamodb_billing_mode == "PROVISIONED" ? 10 : null
  }

  ttl {
    attribute_name = "expires_at"
    enabled        = false
  }

  point_in_time_recovery {
    enabled = true
  }

  tags = merge(
    local.common_tags,
    { Name = "${local.project_name}-user-profiles" }
  )
}

# DynamoDB Table: Job Alerts
resource "aws_dynamodb_table" "alerts" {
  count           = var.enable_dynamodb ? 1 : 0
  name            = "${local.project_name}-alerts"
  billing_mode    = var.dynamodb_billing_mode
  hash_key        = "user_id"
  range_key       = "alert_id"

  attribute {
    name = "user_id"
    type = "S"
  }

  attribute {
    name = "alert_id"
    type = "S"
  }

  attribute {
    name = "is_active"
    type = "S"
  }

  # Global Secondary Index for active alerts
  global_secondary_index {
    name            = "active-alerts-index"
    hash_key        = "user_id"
    range_key       = "is_active"
    projection_type = "ALL"

    write_capacity_units  = var.dynamodb_billing_mode == "PROVISIONED" ? 10 : null
    read_capacity_units   = var.dynamodb_billing_mode == "PROVISIONED" ? 10 : null
  }

  ttl {
    attribute_name = "expires_at"
    enabled        = false
  }

  point_in_time_recovery {
    enabled = true
  }

  tags = merge(
    local.common_tags,
    { Name = "${local.project_name}-alerts" }
  )
}

# CloudWatch Alarm for DynamoDB throttling
resource "aws_cloudwatch_metric_alarm" "dynamodb_throttling" {
  count               = var.enable_dynamodb ? 1 : 0
  alarm_name          = "${local.project_name}-dynamodb-throttling"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "UserErrors"
  namespace           = "AWS/DynamoDB"
  period              = "300"
  statistic           = "Sum"
  threshold           = "0"
  alarm_description   = "Alert when DynamoDB has throttling errors"
  treat_missing_data  = "notBreaching"

  tags = local.common_tags
}
