# EventBridge Rule for Daily Job Ingestion
resource "aws_cloudwatch_event_rule" "job_ingestion" {
  count               = var.enable_lambda ? 1 : 0
  name                = "${local.project_name}-job-ingestion"
  description         = "Trigger job ingestion Lambda daily"
  schedule_expression = var.eventbridge_schedule_expression
  is_enabled          = var.eventbridge_enabled

  tags = merge(
    local.common_tags,
    { Name = "${local.project_name}-ingestion-rule" }
  )
}

# EventBridge Target for Lambda
resource "aws_cloudwatch_event_target" "job_ingestion" {
  count      = var.enable_lambda ? 1 : 0
  rule       = aws_cloudwatch_event_rule.job_ingestion[0].name
  target_id  = "JobIngestionLambda"
  arn        = aws_lambda_function.ingestion[0].arn

  # Pass event data to Lambda
  input = jsonencode({
    source = "eventbridge"
    action = "ingest_jobs"
  })
}

# Permission for EventBridge to invoke Lambda
resource "aws_lambda_permission" "allow_eventbridge_ingestion" {
  count         = var.enable_lambda ? 1 : 0
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.ingestion[0].function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.job_ingestion[0].arn
}

# CloudWatch Alarm for Lambda Errors
resource "aws_cloudwatch_metric_alarm" "lambda_errors" {
  count               = var.enable_lambda ? 1 : 0
  alarm_name          = "${local.project_name}-lambda-errors"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = "1"
  metric_name         = "Errors"
  namespace           = "AWS/Lambda"
  period              = "300"
  statistic           = "Sum"
  threshold           = "1"
  alarm_description   = "Alert when Lambda has errors"
  treat_missing_data  = "notBreaching"

  dimensions = {
    FunctionName = aws_lambda_function.ingestion[0].function_name
  }

  tags = local.common_tags
}

# CloudWatch Alarm for Lambda Duration
resource "aws_cloudwatch_metric_alarm" "lambda_duration" {
  count               = var.enable_lambda ? 1 : 0
  alarm_name          = "${local.project_name}-lambda-duration"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "Duration"
  namespace           = "AWS/Lambda"
  period              = "300"
  statistic           = "Average"
  threshold           = "240000"  # 4 minutes
  alarm_description   = "Alert when Lambda duration is high"
  treat_missing_data  = "notBreaching"

  dimensions = {
    FunctionName = aws_lambda_function.ingestion[0].function_name
  }

  tags = local.common_tags
}
