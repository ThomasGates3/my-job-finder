# Deployment Guide - My Job Finder

## Prerequisites

Before deploying, ensure you have:

- ✅ AWS Account with credentials configured (`~/.aws/credentials`)
- ✅ Terraform 1.5+ installed
- ✅ Python 3.11+ installed
- ✅ Node.js 18+ installed
- ✅ Adzuna API credentials (free tier: https://www.adzuna.com/api)
- ✅ Git configured

### Get Adzuna API Credentials

1. Visit https://www.adzuna.com/api
2. Sign up for free tier (50 requests/day)
3. Save `app_id` and `api_key`

---

## Environment Setup

### Step 1: Clone & Initialize Repository

```bash
cd /Users/tg3/dev/my-job-finder
git init
git remote add origin https://github.com/yourusername/my-job-finder.git
```

### Step 2: Configure Environment Variables

**Backend Environment (.env.local)**
```bash
cp backend/.env.example backend/.env.local
```

Edit `backend/.env.local`:
```env
# Database
DATABASE_URL=postgresql://postgres:password@localhost:5432/my_job_finder
DB_HOST=my-job-finder-db.XXXXXX.us-east-1.rds.amazonaws.com
DB_PORT=5432
DB_USER=postgres
DB_PASSWORD=your_secure_password_here
DB_NAME=my_job_finder

# API Keys
ADZUNA_APP_ID=your_app_id
ADZUNA_API_KEY=your_api_key

# AWS
AWS_REGION=us-east-1
AWS_ACCESS_KEY_ID=your_access_key
AWS_SECRET_ACCESS_KEY=your_secret_key

# Email
SES_SENDER_EMAIL=noreply@myjobfinder.com
SMTP_USER=your_ses_smtp_user
SMTP_PASSWORD=your_ses_smtp_password

# Frontend
REACT_APP_API_URL=https://api.myjobfinder.com
REACT_APP_S3_BUCKET=my-job-finder-data-bucket
```

**Terraform Variables (terraform.tfvars)**
```bash
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
```

Edit `terraform/terraform.tfvars`:
```hcl
aws_region              = "us-east-1"
project_name            = "my-job-finder"
environment             = "prod"
db_master_username      = "postgres"
db_master_password      = "GenerateStrongPassword123!"
adzuna_app_id           = "your_app_id"
adzuna_api_key          = "your_api_key"
ses_sender_email        = "noreply@myjobfinder.com"
```

---

## Configuration Steps

### Step 3: Validate Terraform

```bash
cd terraform
terraform init
terraform validate
# Expected: Success! Configuration is valid.
```

### Step 4: Plan Infrastructure

```bash
terraform plan -var-file=terraform.tfvars -out=tfplan
```

**Review the plan:**
- [ ] Verify S3 bucket naming
- [ ] Confirm RDS instance size (db.t3.micro for cost optimization)
- [ ] Check DynamoDB on-demand pricing
- [ ] Verify Lambda IAM roles

### Step 5: Apply Infrastructure

```bash
terraform apply tfplan
```

**Expected Output:**
```
1. Creating S3 bucket...
my-job-finder-data-bucket-XXXXXX
✓ S3 bucket created: my-job-finder-data-bucket-XXXXXX

2. Creating RDS PostgreSQL database...
my-job-finder-db.XXXXXX.us-east-1.rds.amazonaws.com
✓ RDS instance created with snapshot capability enabled

3. Creating DynamoDB tables...
✓ saved_jobs table created (on-demand pricing)
✓ user_profiles table created
✓ alerts table created

4. Configuring IAM roles & policies...
✓ Lambda execution role created
✓ RDS pause/resume policy attached

5. Deploying Lambda functions...
✓ Job ingestion Lambda packaged & deployed
✓ Alert processor Lambda deployed
✓ RDS lifecycle Lambda deployed

6. Configuring EventBridge scheduler...
✓ Daily job ingestion rule created (2 AM UTC)

7. Setting up SES email sending...
✓ SES sender email configured

8. Deploying frontend...
✓ React frontend built (production minified)
✓ Frontend uploaded to S3
✓ CloudFront distribution configured

9. Setting up monitoring...
✓ CloudWatch log groups created
✓ CloudWatch alarms configured (cost overruns, errors)

10. Running smoke tests...
✓ RDS connectivity verified
✓ S3 access verified
✓ Lambda permissions verified
✓ API Gateway endpoints healthy

✅ Deployment complete!

Outputs:
- Frontend URL: https://d1234abcd.cloudfront.net
- API Gateway URL: https://api-1234.execute-api.us-east-1.amazonaws.com
- RDS Endpoint: my-job-finder-db.XXXXXX.us-east-1.rds.amazonaws.com
- S3 Bucket: my-job-finder-data-bucket-XXXXXX
```

---

## Build & Deployment Commands

### Build Backend (Python)

```bash
cd backend

# Create virtual environment
python3 -m venv venv
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Run tests (optional)
python -m pytest tests/ -v

# Package for Lambda
chmod +x ../scripts/package_lambda.sh
../scripts/package_lambda.sh
# Creates: lambda_ingestion.zip, lambda_alerts.zip
```

### Build Frontend (React)

```bash
cd frontend

# Install dependencies
npm install

# Build for production
npm run build
# Creates: build/ directory with minified code

# Deploy to S3 (Terraform handles this)
# Or manually:
aws s3 sync build/ s3://my-job-finder-data-bucket/website/
```

### Deploy with Terraform

```bash
cd terraform

# Deploy all infrastructure + Lambda functions
terraform apply -auto-approve

# Or update just frontend
terraform apply -target=aws_s3_object.frontend_build -auto-approve
```

---

## Verification Steps

### Step 6: Verify RDS Connection

```bash
# Get RDS endpoint
RDS_ENDPOINT=$(terraform output -raw rds_endpoint)

# Connect to database
psql -h $RDS_ENDPOINT -U postgres -d my_job_finder

# Expected: psql prompt (postgres=#)
# Query: SELECT 1;
# Expected: 1

# Exit: \q
```

### Step 7: Verify S3 Buckets

```bash
# List S3 buckets
aws s3 ls | grep my-job-finder

# Expected:
# 2025-10-31 14:32:00 my-job-finder-data-bucket-XXXXXX

# Check bucket contents
aws s3 ls s3://my-job-finder-data-bucket-XXXXXX/

# Expected: (empty initially, will populate after first ingestion)
```

### Step 8: Verify DynamoDB Tables

```bash
# List tables
aws dynamodb list-tables

# Expected:
# [
#   "my-job-finder-alerts",
#   "my-job-finder-saved_jobs",
#   "my-job-finder-user_profiles"
# ]

# Check table schema
aws dynamodb describe-table --table-name my-job-finder-saved_jobs
```

### Step 9: Verify Lambda Functions

```bash
# List Lambda functions
aws lambda list-functions --query 'Functions[?contains(FunctionName, `my-job-finder`)].FunctionName'

# Expected:
# [
#   "my-job-finder-ingestion",
#   "my-job-finder-alert-processor",
#   "my-job-finder-rds-lifecycle"
# ]

# Test ingestion Lambda
aws lambda invoke \
  --function-name my-job-finder-ingestion \
  --cli-binary-format raw-in-base64-out \
  --payload '{}' \
  /tmp/lambda_response.json

# Check response
cat /tmp/lambda_response.json
# Expected: { "statusCode": 200, "body": "Ingestion complete" }
```

### Step 10: Verify EventBridge Rule

```bash
# Describe scheduler rule
aws events describe-rule --name my-job-finder-daily-ingestion

# Expected:
# {
#   "Name": "my-job-finder-daily-ingestion",
#   "State": "ENABLED",
#   "ScheduleExpression": "cron(0 2 * * ? *)"  # 2 AM UTC
# }

# List rule targets
aws events list-targets-by-rule --rule my-job-finder-daily-ingestion

# Expected: Lambda function target
```

### Step 11: Verify Frontend Deployment

```bash
# Get CloudFront URL
CLOUDFRONT_URL=$(terraform output -raw cloudfront_url)

# Test accessibility
curl -I https://$CLOUDFRONT_URL

# Expected: HTTP/2 200 OK
```

### Step 12: Verify IAM Permissions

```bash
# Check Lambda execution role policies
aws iam list-attached-role-policies \
  --role-name my-job-finder-lambda-role

# Expected policies:
# - AWSLambdaBasicExecutionRole (CloudWatch logs)
# - my-job-finder-rds-policy (RDS access)
# - my-job-finder-s3-policy (S3 access)
# - my-job-finder-dynamodb-policy (DynamoDB access)
# - my-job-finder-secrets-policy (Secrets Manager)
```

---

## Expected Output After Deployment

### CloudWatch Logs (First Ingestion)

```
2025-10-31 14:00:00 [INFO] Starting job ingestion...
2025-10-31 14:02:15 [INFO] RDS instance started: my-job-finder-db
2025-10-31 14:03:45 [INFO] Connected to PostgreSQL
2025-10-31 14:05:12 [INFO] Fetching jobs from Adzuna API...
2025-10-31 14:05:32 [INFO] Received 50 jobs from page 1
2025-10-31 14:05:52 [INFO] Received 50 jobs from page 2
2025-10-31 14:06:15 [INFO] Total jobs fetched: 100
2025-10-31 14:06:45 [INFO] Deduplicating jobs...
2025-10-31 14:07:02 [INFO] Deduplicated to 98 unique jobs
2025-10-31 14:08:15 [INFO] Parsing job descriptions (NLP)...
2025-10-31 14:09:30 [INFO] Extracted skills & relocation flags
2025-10-31 14:10:00 [INFO] Inserting jobs into PostgreSQL...
2025-10-31 14:10:45 [INFO] Generating metrics.json...
2025-10-31 14:11:00 [INFO] Uploading to S3...
2025-10-31 14:11:15 [INFO] Creating RDS snapshot: my-job-finder-db-2025-10-31
2025-10-31 14:12:00 [INFO] Stopping RDS instance...
2025-10-31 14:12:15 [INFO] Ingestion complete in 12 minutes 15 seconds
```

### S3 Files After First Ingestion

```bash
aws s3 ls s3://my-job-finder-data-bucket-XXXXXX/

# Expected:
# 2025-10-31 14:11:00      12345 jobs.json
# 2025-10-31 14:11:00       5678 metrics.json
# 2025-10-31 14:12:00          0 website/index.html
```

### metrics.json Content

```json
{
  "timestamp": "2025-10-31T14:11:00Z",
  "total_jobs": 98,
  "metrics": {
    "cloud_engineer_roles": 34,
    "cloud_devops_engineer_roles": 28,
    "cloud_ai_engineer_roles": 12,
    "roles_with_relocation": 23,
    "roles_with_security_clearance": 8
  },
  "ingestion": {
    "new_jobs_today": 98,
    "sources": ["adzuna"],
    "execution_time_minutes": 12
  }
}
```

---

## Troubleshooting

### Issue: Terraform Apply Fails with "Access Denied"

**Solution:**
```bash
# Verify AWS credentials
aws sts get-caller-identity

# Should return your AWS account ID

# If not working, re-configure:
aws configure
# Enter: Access Key ID, Secret Access Key, Default Region (us-east-1)
```

### Issue: RDS Instance Fails to Start

**Solution:**
```bash
# Check RDS status
aws rds describe-db-instances \
  --db-instance-identifier my-job-finder-db \
  --query 'DBInstances[0].DBInstanceStatus'

# If "incompatible-parameters", modify parameter group:
aws rds modify-db-instance \
  --db-instance-identifier my-job-finder-db \
  --db-parameter-group-name default.postgres13 \
  --apply-immediately
```

### Issue: Lambda Timeout During Ingestion

**Solution:**
```bash
# Increase Lambda timeout to 5 minutes
aws lambda update-function-configuration \
  --function-name my-job-finder-ingestion \
  --timeout 300
```

### Issue: S3 Upload Fails

**Solution:**
```bash
# Verify S3 bucket exists and is accessible
aws s3api head-bucket --bucket my-job-finder-data-bucket-XXXXXX

# If not found, check bucket name:
aws s3 ls | grep my-job-finder

# Verify Lambda S3 permissions:
aws iam get-role-policy \
  --role-name my-job-finder-lambda-role \
  --policy-name s3-access-policy
```

### Issue: Email Alerts Not Sending

**Solution:**
```bash
# Verify SES sender email is verified
aws ses verify-email-address --email-address noreply@myjobfinder.com

# Check SES sending quota
aws ses get-account-sending-enabled

# Check CloudWatch logs
aws logs tail /aws/lambda/my-job-finder-alert-processor --follow
```

---

## Rollback Procedure

If deployment fails or you need to rollback:

```bash
# Destroy all AWS resources
cd terraform
terraform destroy -auto-approve

# Expected:
# 1. Deleting S3 bucket...
# ✓ S3 bucket deleted
# 2. Deleting RDS instance...
# ✓ RDS instance deleted
# 3. Deleting DynamoDB tables...
# ✓ DynamoDB tables deleted
# 4. Deleting Lambda functions...
# ✓ Lambda functions deleted
# 5. Deleting IAM roles...
# ✓ IAM roles deleted

# ✅ All resources destroyed

# Cost: $0/month
```

---

## Cost Monitoring

### Set Up Billing Alert

```bash
# Monitor CloudWatch alarm for cost
aws cloudwatch put-metric-alarm \
  --alarm-name my-job-finder-monthly-cost \
  --alarm-description "Alert if monthly cost exceeds $50" \
  --metric-name EstimatedCharges \
  --namespace AWS/Billing \
  --statistic Maximum \
  --period 86400 \
  --evaluation-periods 1 \
  --threshold 50 \
  --comparison-operator GreaterThanThreshold \
  --alarm-actions arn:aws:sns:us-east-1:ACCOUNT_ID:alert-topic
```

### Monthly Cost Check

```bash
# Get estimated charges
aws ce get-cost-and-usage \
  --time-period Start=2025-10-01,End=2025-10-31 \
  --granularity MONTHLY \
  --metrics "UnblendedCost" \
  --group-by Type=DIMENSION,Key=SERVICE

# Expected: ~$14 total
```

---

## Maintenance Tasks

### Weekly
- [ ] Monitor CloudWatch logs for errors
- [ ] Verify job ingestion completing successfully
- [ ] Check S3 metrics.json file is current

### Monthly
- [ ] Review AWS billing ($14/month expected)
- [ ] Check RDS snapshot count (should be ~30)
- [ ] Review DynamoDB usage metrics

### Quarterly
- [ ] Update Adzuna API credentials if changed
- [ ] Review job data quality (sample jobs)
- [ ] Update Terraform to latest version

---

## Next Steps

After successful deployment:

1. ✅ Verify all services operational (Verification Steps 6-12)
2. ✅ Test job ingestion (trigger Lambda manually)
3. ✅ Access frontend at CloudFront URL
4. ✅ Test search & filtering
5. ✅ Create test alert
6. ✅ Monitor CloudWatch logs
7. ✅ Review metrics.json content
8. ✅ Optimize Lambda timeout/memory as needed

For issues, check:
- CloudWatch logs: `aws logs tail /aws/lambda/my-job-finder-ingestion --follow`
- Terraform state: `terraform state list`
- AWS console: RDS, Lambda, S3, DynamoDB dashboards
