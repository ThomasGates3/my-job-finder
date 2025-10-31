# S3 Bucket for Job Data & Assets
resource "aws_s3_bucket" "data" {
  count  = var.enable_s3 ? 1 : 0
  bucket = "${local.project_name}-data-${data.aws_caller_identity.current.account_id}"

  tags = merge(
    local.common_tags,
    { Name = "${local.project_name}-data" }
  )
}

# Enable versioning for data bucket
resource "aws_s3_bucket_versioning" "data" {
  count  = var.enable_s3 ? 1 : 0
  bucket = aws_s3_bucket.data[0].id

  versioning_configuration {
    status = var.s3_bucket_versioning_enabled ? "Enabled" : "Suspended"
  }
}

# Enable encryption for data bucket
resource "aws_s3_bucket_server_side_encryption_configuration" "data" {
  count  = var.enable_s3 ? 1 : 0
  bucket = aws_s3_bucket.data[0].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Block public access for data bucket
resource "aws_s3_bucket_public_access_block" "data" {
  count  = var.enable_s3 ? 1 : 0
  bucket = aws_s3_bucket.data[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Lifecycle rule for old RDS snapshots
resource "aws_s3_bucket_lifecycle_configuration" "data" {
  count  = var.enable_s3 ? 1 : 0
  bucket = aws_s3_bucket.data[0].id

  rule {
    id     = "delete-old-snapshots"
    status = "Enabled"

    expiration {
      days = var.s3_lifecycle_days
    }

    filter {
      prefix = "rds-snapshots/"
    }
  }

  rule {
    id     = "delete-old-logs"
    status = "Enabled"

    expiration {
      days = 30
    }

    filter {
      prefix = "logs/"
    }
  }
}

# S3 Bucket for Frontend (public)
resource "aws_s3_bucket" "frontend" {
  count  = var.enable_s3 ? 1 : 0
  bucket = "${local.project_name}-frontend-${data.aws_caller_identity.current.account_id}"

  tags = merge(
    local.common_tags,
    { Name = "${local.project_name}-frontend" }
  )
}

# Enable versioning for frontend bucket
resource "aws_s3_bucket_versioning" "frontend" {
  count  = var.enable_s3 ? 1 : 0
  bucket = aws_s3_bucket.frontend[0].id

  versioning_configuration {
    status = "Enabled"
  }
}

# Enable encryption for frontend bucket
resource "aws_s3_bucket_server_side_encryption_configuration" "frontend" {
  count  = var.enable_s3 ? 1 : 0
  bucket = aws_s3_bucket.frontend[0].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Public access policy for frontend bucket
resource "aws_s3_bucket_public_access_block" "frontend" {
  count  = var.enable_s3 ? 1 : 0
  bucket = aws_s3_bucket.frontend[0].id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# Bucket policy for public read access
resource "aws_s3_bucket_policy" "frontend" {
  count  = var.enable_s3 ? 1 : 0
  bucket = aws_s3_bucket.frontend[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "PublicReadGetObject"
        Effect = "Allow"
        Principal = "*"
        Action = "s3:GetObject"
        Resource = "${aws_s3_bucket.frontend[0].arn}/*"
      }
    ]
  })
}

# S3 website configuration
resource "aws_s3_bucket_website_configuration" "frontend" {
  count  = var.enable_s3 ? 1 : 0
  bucket = aws_s3_bucket.frontend[0].id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "index.html"
  }
}

# CORS configuration for frontend bucket
resource "aws_s3_bucket_cors_configuration" "frontend" {
  count  = var.enable_s3 ? 1 : 0
  bucket = aws_s3_bucket.frontend[0].id

  cors_rule {
    allowed_headers = ["*"]
    allowed_methods = ["GET", "HEAD"]
    allowed_origins = ["*"]
    expose_headers  = ["ETag"]
    max_age_seconds = 3000
  }
}

# CORS configuration for data bucket (for frontend access)
resource "aws_s3_bucket_cors_configuration" "data" {
  count  = var.enable_s3 ? 1 : 0
  bucket = aws_s3_bucket.data[0].id

  cors_rule {
    allowed_headers = ["*"]
    allowed_methods = ["GET"]
    allowed_origins = ["*"]
    expose_headers  = ["x-amz-version-id"]
    max_age_seconds = 3000
  }
}
