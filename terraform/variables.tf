# AWS Configuration
variable "aws_region" {
  description = "AWS region for all resources"
  type        = string
  default     = "us-east-1"
}

variable "aws_profile" {
  description = "AWS profile to use"
  type        = string
  default     = "default"
}

# Project Configuration
variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
  default     = "my-job-finder"
}

variable "environment" {
  description = "Environment (dev, staging, prod)"
  type        = string
  default     = "prod"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

# Database Configuration
variable "db_instance_class" {
  description = "RDS instance type (t3.micro for MVP)"
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  description = "RDS allocated storage in GB"
  type        = number
  default     = 20
}

variable "db_master_username" {
  description = "RDS master username"
  type        = string
  default     = "postgres"
  sensitive   = true
}

variable "db_master_password" {
  description = "RDS master password (must be 8+ chars, mixed case, numbers, special chars)"
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.db_master_password) >= 8
    error_message = "DB password must be at least 8 characters."
  }
}

variable "db_backup_retention" {
  description = "RDS backup retention in days"
  type        = number
  default     = 7
}

variable "db_skip_final_snapshot" {
  description = "Skip final snapshot when destroying RDS"
  type        = bool
  default     = false
}

variable "db_final_snapshot_name" {
  description = "Final snapshot name before deletion"
  type        = string
  default     = "my-job-finder-final-snapshot"
}

# DynamoDB Configuration
variable "dynamodb_billing_mode" {
  description = "DynamoDB billing mode (PAY_PER_REQUEST or PROVISIONED)"
  type        = string
  default     = "PAY_PER_REQUEST"

  validation {
    condition     = contains(["PAY_PER_REQUEST", "PROVISIONED"], var.dynamodb_billing_mode)
    error_message = "Billing mode must be PAY_PER_REQUEST or PROVISIONED."
  }
}

# S3 Configuration
variable "s3_bucket_versioning_enabled" {
  description = "Enable S3 bucket versioning"
  type        = bool
  default     = true
}

variable "s3_lifecycle_days" {
  description = "Delete old RDS snapshots after N days"
  type        = number
  default     = 90
}

# Lambda Configuration
variable "lambda_timeout" {
  description = "Lambda timeout in seconds"
  type        = number
  default     = 300  # 5 minutes
}

variable "lambda_memory" {
  description = "Lambda memory in MB"
  type        = number
  default     = 512
}

variable "lambda_description" {
  description = "Lambda function description"
  type        = string
  default     = "My Job Finder job ingestion function"
}

variable "lambda_python_version" {
  description = "Lambda Python runtime version"
  type        = string
  default     = "python3.11"
}

# EventBridge Configuration
variable "eventbridge_schedule_expression" {
  description = "Cron expression for job ingestion schedule (2 AM UTC daily)"
  type        = string
  default     = "cron(0 2 * * ? *)"
}

variable "eventbridge_enabled" {
  description = "Enable EventBridge rule for daily job ingestion"
  type        = bool
  default     = true
}

# SES Configuration
variable "ses_sender_email" {
  description = "SES sender email address (must be verified)"
  type        = string
  default     = "noreply@myjobfinder.com"
}

# API Configuration
variable "api_gateway_throttle_burst_limit" {
  description = "API Gateway throttle burst limit"
  type        = number
  default     = 5000
}

variable "api_gateway_throttle_rate_limit" {
  description = "API Gateway throttle rate limit"
  type        = number
  default     = 10000
}

# Adzuna API Configuration
variable "adzuna_app_id" {
  description = "Adzuna API app ID"
  type        = string
  sensitive   = true
}

variable "adzuna_api_key" {
  description = "Adzuna API key"
  type        = string
  sensitive   = true
}

# Tags
variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default = {
    Project     = "my-job-finder"
    Environment = "prod"
    ManagedBy   = "Terraform"
    Owner       = "DevOps"
  }
}

# Enable/Disable Features
variable "enable_rds" {
  description = "Enable RDS PostgreSQL database"
  type        = bool
  default     = true
}

variable "enable_dynamodb" {
  description = "Enable DynamoDB tables"
  type        = bool
  default     = true
}

variable "enable_s3" {
  description = "Enable S3 buckets"
  type        = bool
  default     = true
}

variable "enable_lambda" {
  description = "Enable Lambda functions"
  type        = bool
  default     = true
}

variable "enable_api_gateway" {
  description = "Enable API Gateway"
  type        = bool
  default     = true
}

variable "enable_cloudfront" {
  description = "Enable CloudFront CDN"
  type        = bool
  default     = true
}

variable "enable_ses" {
  description = "Enable SES email service"
  type        = bool
  default     = true
}
