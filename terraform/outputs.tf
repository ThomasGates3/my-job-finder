# RDS Outputs
output "rds_endpoint" {
  description = "RDS PostgreSQL endpoint"
  value       = try(aws_db_instance.main[0].endpoint, null)
}

output "rds_database_name" {
  description = "RDS database name"
  value       = try(aws_db_instance.main[0].db_name, null)
}

output "rds_instance_id" {
  description = "RDS instance identifier"
  value       = try(aws_db_instance.main[0].id, null)
}

# S3 Outputs
output "s3_bucket_name" {
  description = "S3 data bucket name"
  value       = try(aws_s3_bucket.data[0].id, null)
}

output "s3_bucket_arn" {
  description = "S3 data bucket ARN"
  value       = try(aws_s3_bucket.data[0].arn, null)
}

output "s3_frontend_bucket_name" {
  description = "S3 frontend bucket name"
  value       = try(aws_s3_bucket.frontend[0].id, null)
}

# DynamoDB Outputs
output "dynamodb_saved_jobs_table" {
  description = "DynamoDB saved jobs table name"
  value       = try(aws_dynamodb_table.saved_jobs[0].name, null)
}

output "dynamodb_user_profiles_table" {
  description = "DynamoDB user profiles table name"
  value       = try(aws_dynamodb_table.user_profiles[0].name, null)
}

output "dynamodb_alerts_table" {
  description = "DynamoDB alerts table name"
  value       = try(aws_dynamodb_table.alerts[0].name, null)
}

# Lambda Outputs
output "lambda_ingestion_function_name" {
  description = "Job ingestion Lambda function name"
  value       = try(aws_lambda_function.ingestion[0].function_name, null)
}

output "lambda_ingestion_arn" {
  description = "Job ingestion Lambda ARN"
  value       = try(aws_lambda_function.ingestion[0].arn, null)
}

output "lambda_alert_processor_function_name" {
  description = "Alert processor Lambda function name"
  value       = try(aws_lambda_function.alert_processor[0].function_name, null)
}

# API Gateway Outputs
output "api_gateway_invoke_url" {
  description = "API Gateway invoke URL"
  value       = try(aws_api_gateway_stage.main[0].invoke_url, null)
}

output "api_gateway_id" {
  description = "API Gateway ID"
  value       = try(aws_api_gateway_rest_api.main[0].id, null)
}

# CloudFront Outputs
output "cloudfront_domain_name" {
  description = "CloudFront distribution domain name"
  value       = try(aws_cloudfront_distribution.frontend[0].domain_name, null)
}

output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID"
  value       = try(aws_cloudfront_distribution.frontend[0].id, null)
}

# EventBridge Outputs
output "eventbridge_rule_name" {
  description = "EventBridge rule name for job ingestion"
  value       = try(aws_cloudwatch_event_rule.job_ingestion[0].name, null)
}

# Secrets Manager Outputs
output "adzuna_credentials_secret_arn" {
  description = "Adzuna API credentials secret ARN"
  value       = try(aws_secretsmanager_secret.adzuna[0].arn, null)
}

# IAM Outputs
output "lambda_execution_role_arn" {
  description = "Lambda execution role ARN"
  value       = try(aws_iam_role.lambda_execution[0].arn, null)
}

# Summary Output
output "deployment_summary" {
  description = "Deployment summary"
  value = {
    project          = var.project_name
    environment      = var.environment
    region           = var.aws_region
    account_id       = data.aws_caller_identity.current.account_id
    rds_endpoint     = try(aws_db_instance.main[0].endpoint, "NOT DEPLOYED")
    s3_bucket        = try(aws_s3_bucket.data[0].id, "NOT DEPLOYED")
    api_url          = try(aws_api_gateway_stage.main[0].invoke_url, "NOT DEPLOYED")
    cloudfront_url   = try("https://${aws_cloudfront_distribution.frontend[0].domain_name}", "NOT DEPLOYED")
    lambda_function  = try(aws_lambda_function.ingestion[0].function_name, "NOT DEPLOYED")
  }
}
