# Placeholder for Lambda configuration
# Lambda functions will be created and deployed separately
# This file shows the structure for future Lambda deployments

# Example Lambda function for Job Ingestion
# resource "aws_lambda_function" "ingestion" {
#   count            = var.enable_lambda ? 1 : 0
#   filename         = "lambda_ingestion.zip"
#   function_name    = "${local.project_name}-ingestion"
#   role             = aws_iam_role.lambda_execution[0].arn
#   handler          = "index.lambda_handler"
#   runtime          = var.lambda_python_version
#   timeout          = var.lambda_timeout
#   memory_size      = var.lambda_memory
#   description      = "Job ingestion from Adzuna API"
#
#   vpc_config {
#     subnet_ids         = data.aws_subnets.default.ids
#     security_group_ids = [aws_security_group.lambda[0].id]
#   }
#
#   environment {
#     variables = {
#       RDS_ENDPOINT        = try(aws_db_instance.main[0].endpoint, "")
#       RDS_DATABASE        = try(aws_db_instance.main[0].db_name, "")
#       RDS_USER            = var.db_master_username
#       S3_BUCKET           = try(aws_s3_bucket.data[0].id, "")
#       ADZUNA_SECRET_NAME  = aws_secretsmanager_secret.adzuna.name
#       AWS_REGION          = var.aws_region
#     }
#   }
#
#   depends_on = [
#     aws_iam_role_policy.lambda_s3,
#     aws_iam_role_policy.lambda_rds,
#     aws_iam_role_policy.lambda_secrets
#   ]
#
#   tags = merge(
#     local.common_tags,
#     { Name = "${local.project_name}-ingestion" }
#   )
# }

# CloudWatch Log Group for Lambda
resource "aws_cloudwatch_log_group" "lambda_ingestion" {
  count             = var.enable_lambda ? 1 : 0
  name              = "/aws/lambda/${local.project_name}-ingestion"
  retention_in_days = 14

  tags = merge(
    local.common_tags,
    { Name = "${local.project_name}-lambda-logs" }
  )
}

resource "aws_cloudwatch_log_group" "lambda_alerts" {
  count             = var.enable_lambda ? 1 : 0
  name              = "/aws/lambda/${local.project_name}-alert-processor"
  retention_in_days = 14

  tags = merge(
    local.common_tags,
    { Name = "${local.project_name}-alert-logs" }
  )
}

# Placeholder resources for Lambda functions (to be created in next phase)
resource "aws_lambda_function" "ingestion" {
  count = var.enable_lambda ? 1 : 0
  filename = "${path.module}/../backend/lambda_functions/ingestion.zip"
  function_name = "${local.project_name}-ingestion"
  role = aws_iam_role.lambda_execution[0].arn
  handler = "index.lambda_handler"
  runtime = var.lambda_python_version
  timeout = var.lambda_timeout
  memory_size = var.lambda_memory
  description = var.lambda_description

  vpc_config {
    subnet_ids = data.aws_subnets.default.ids
    security_group_ids = [aws_security_group.lambda[0].id]
  }

  environment {
    variables = {
      RDS_ENDPOINT = try(aws_db_instance.main[0].endpoint, "")
      RDS_DATABASE = try(aws_db_instance.main[0].db_name, "")
      RDS_USER = var.db_master_username
      S3_BUCKET = try(aws_s3_bucket.data[0].id, "")
      ADZUNA_SECRET_NAME = aws_secretsmanager_secret.adzuna.name
      AWS_REGION = var.aws_region
    }
  }

  depends_on = [
    aws_cloudwatch_log_group.lambda_ingestion
  ]

  tags = merge(
    local.common_tags,
    { Name = "${local.project_name}-ingestion" }
  )
}

resource "aws_lambda_function" "alert_processor" {
  count = var.enable_lambda ? 1 : 0
  filename = "${path.module}/../backend/lambda_functions/alert_processor.zip"
  function_name = "${local.project_name}-alert-processor"
  role = aws_iam_role.lambda_execution[0].arn
  handler = "index.lambda_handler"
  runtime = var.lambda_python_version
  timeout = var.lambda_timeout
  memory_size = var.lambda_memory
  description = "Alert processor for matching jobs"

  vpc_config {
    subnet_ids = data.aws_subnets.default.ids
    security_group_ids = [aws_security_group.lambda[0].id]
  }

  environment {
    variables = {
      RDS_ENDPOINT = try(aws_db_instance.main[0].endpoint, "")
      RDS_DATABASE = try(aws_db_instance.main[0].db_name, "")
      RDS_USER = var.db_master_username
      DYNAMODB_ALERTS_TABLE = try(aws_dynamodb_table.alerts[0].name, "")
      SES_SENDER_EMAIL = var.ses_sender_email
      AWS_REGION = var.aws_region
    }
  }

  depends_on = [
    aws_cloudwatch_log_group.lambda_alerts
  ]

  tags = merge(
    local.common_tags,
    { Name = "${local.project_name}-alert-processor" }
  )
}
