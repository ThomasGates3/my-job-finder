# IAM Role for Lambda Execution
resource "aws_iam_role" "lambda_execution" {
  count = var.enable_lambda ? 1 : 0
  name  = "${local.project_name}-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(
    local.common_tags,
    { Name = "${local.project_name}-lambda-role" }
  )
}

# Lambda Basic Execution Policy (CloudWatch Logs)
resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  count      = var.enable_lambda ? 1 : 0
  role       = aws_iam_role.lambda_execution[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Lambda VPC Execution Policy (for RDS access)
resource "aws_iam_role_policy_attachment" "lambda_vpc_execution" {
  count      = var.enable_lambda && var.enable_rds ? 1 : 0
  role       = aws_iam_role.lambda_execution[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}

# Custom policy for Lambda to access S3
resource "aws_iam_role_policy" "lambda_s3" {
  count = var.enable_lambda && var.enable_s3 ? 1 : 0
  name  = "${local.project_name}-lambda-s3-policy"
  role  = aws_iam_role.lambda_execution[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ]
        Resource = "${aws_s3_bucket.data[0].arn}/*"
      },
      {
        Effect = "Allow"
        Action = [
          "s3:ListBucket"
        ]
        Resource = aws_s3_bucket.data[0].arn
      }
    ]
  })
}

# Custom policy for Lambda to access DynamoDB
resource "aws_iam_role_policy" "lambda_dynamodb" {
  count = var.enable_lambda && var.enable_dynamodb ? 1 : 0
  name  = "${local.project_name}-lambda-dynamodb-policy"
  role  = aws_iam_role.lambda_execution[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:UpdateItem",
          "dynamodb:Query",
          "dynamodb:Scan"
        ]
        Resource = [
          aws_dynamodb_table.saved_jobs[0].arn,
          aws_dynamodb_table.user_profiles[0].arn,
          aws_dynamodb_table.alerts[0].arn
        ]
      }
    ]
  })
}

# Custom policy for Lambda to access Secrets Manager
resource "aws_iam_role_policy" "lambda_secrets" {
  count = var.enable_lambda ? 1 : 0
  name  = "${local.project_name}-lambda-secrets-policy"
  role  = aws_iam_role.lambda_execution[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue"
        ]
        Resource = aws_secretsmanager_secret.adzuna[0].arn
      }
    ]
  })
}

# Custom policy for Lambda to access SES
resource "aws_iam_role_policy" "lambda_ses" {
  count = var.enable_lambda && var.enable_ses ? 1 : 0
  name  = "${local.project_name}-lambda-ses-policy"
  role  = aws_iam_role.lambda_execution[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ses:SendEmail",
          "ses:SendRawEmail"
        ]
        Resource = "*"
      }
    ]
  })
}

# Custom policy for Lambda to manage RDS
resource "aws_iam_role_policy" "lambda_rds" {
  count = var.enable_lambda && var.enable_rds ? 1 : 0
  name  = "${local.project_name}-lambda-rds-policy"
  role  = aws_iam_role.lambda_execution[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "rds:StartDBInstance",
          "rds:StopDBInstance",
          "rds:DescribeDBInstances",
          "rds:CreateDBSnapshot",
          "rds:DescribeDBSnapshots"
        ]
        Resource = aws_db_instance.main[0].arn
      }
    ]
  })
}

# Security Group for Lambda
resource "aws_security_group" "lambda" {
  count       = var.enable_lambda && var.enable_rds ? 1 : 0
  name        = "${local.project_name}-lambda-sg"
  description = "Security group for Lambda functions"
  vpc_id      = data.aws_vpc.default.id

  # Allow outbound to RDS
  egress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.rds[0].id]
    description     = "PostgreSQL to RDS"
  }

  # Allow outbound HTTPS (for API calls)
  egress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTPS"
  }

  # Allow outbound HTTP (for API calls)
  egress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTP"
  }

  tags = merge(
    local.common_tags,
    { Name = "${local.project_name}-lambda-sg" }
  )
}
