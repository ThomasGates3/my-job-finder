# My Job Finder - Architecture Documentation

## System Overview

My Job Finder is a cost-optimized, serverless job discovery platform built on AWS with a hybrid on-demand + snapshot-based storage model.

### Key Design Principles

1. **Cost Optimization:** RDS paused 90% of the time, S3 caching for instant search
2. **Serverless-First:** Lambda functions, DynamoDB, SES - no servers to manage
3. **Event-Driven:** EventBridge scheduler triggers daily job ingestion
4. **Data Persistence:** RDS snapshots provide infinite retention at minimal cost
5. **Search Performance:** S3 JSON caching + CloudFront CDN for <500ms queries

---

## Database Schema

### PostgreSQL Tables (RDS)

#### 1. Jobs Table

```sql
CREATE TABLE jobs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  job_board VARCHAR(50) NOT NULL,  -- 'adzuna', 'ziprecruiter', 'jobspikr'
  job_board_id VARCHAR(255) NOT NULL UNIQUE,  -- External job ID

  -- Basic Information
  title VARCHAR(255) NOT NULL,
  company VARCHAR(255) NOT NULL,
  description TEXT,
  url TEXT,

  -- Location & Work Type
  location_primary VARCHAR(255),  -- "New York, NY"
  location_secondary VARCHAR(255),  -- Multi-office roles
  location_lat FLOAT,
  location_lng FLOAT,
  work_type VARCHAR(50),  -- 'remote', 'hybrid', 'on_site'

  -- Compensation
  salary_min INTEGER,
  salary_max INTEGER,
  salary_currency VARCHAR(3) DEFAULT 'USD',
  salary_period VARCHAR(50),  -- 'annual', 'hourly'

  -- Cloud-Specific Fields
  required_skills JSONB,  -- ["Terraform", "AWS", "Kubernetes"]
  cloud_platforms JSONB,  -- ["AWS", "Azure", "GCP"]
  seniority_level VARCHAR(50),  -- "junior", "mid", "senior", "staff"
  experience_years_min INTEGER,
  experience_years_max INTEGER,

  -- Relocation & Visa
  relocation_offered BOOLEAN DEFAULT FALSE,
  relocation_assistance_type VARCHAR(255),  -- "full", "partial", "visa_only"
  visa_sponsorship_offered BOOLEAN DEFAULT FALSE,
  visa_types_supported JSONB,  -- ["H1-B", "EB", "TN", "O-1"]

  -- NLP & Parsing Metadata
  extracted_skills JSONB,  -- Skills extracted from description
  relocation_keywords_found JSONB,  -- Keywords that triggered relocation flag
  security_clearance_required BOOLEAN DEFAULT FALSE,
  clearance_type VARCHAR(100),  -- "Top Secret", "Secret", etc.

  -- Data Quality
  job_board_posted_date TIMESTAMP,
  job_board_expires_date TIMESTAMP,
  duplicate_of UUID REFERENCES jobs(id),  -- Link to canonical job
  is_duplicate BOOLEAN DEFAULT FALSE,

  -- Metadata
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  indexed_at TIMESTAMP,
  nlp_processed_at TIMESTAMP,

  -- Indexes for Performance
  INDEX idx_company (company),
  INDEX idx_title (title),
  INDEX idx_location (location_primary),
  INDEX idx_work_type (work_type),
  INDEX idx_cloud_platforms (cloud_platforms),
  INDEX idx_relocation (relocation_offered),
  INDEX idx_seniority (seniority_level),
  INDEX idx_salary (salary_min, salary_max),
  INDEX idx_posted_date (job_board_posted_date),
  FULLTEXT INDEX idx_search (title, description, company)
);
```

#### 2. User Profiles Table

```sql
CREATE TABLE user_profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255),  -- bcrypt hashed

  -- Profile Information
  first_name VARCHAR(100),
  last_name VARCHAR(100),
  avatar_url VARCHAR(500),
  bio TEXT,

  -- Location & Preferences
  current_location VARCHAR(255),  -- "San Francisco, CA"
  current_location_lat FLOAT,
  current_location_lng FLOAT,
  willing_to_relocate BOOLEAN DEFAULT FALSE,
  preferred_locations JSONB,  -- ["San Francisco", "New York", "Remote"]
  location_radius_miles INTEGER,  -- 50, 100, any

  -- Cloud Skills
  primary_cloud VARCHAR(50),  -- "AWS", "Azure", "GCP", "multi"
  secondary_clouds JSONB,  -- ["Azure", "GCP"]
  skills JSONB,  -- ["Terraform", "Kubernetes", "CloudFormation", "Docker"]
  proficiency_levels JSONB,  -- {"Terraform": "expert", "AWS": "intermediate"}
  years_experience INTEGER,

  -- Job Preferences
  seniority_level VARCHAR(50),  -- "mid", "senior", "staff"
  job_titles_interested JSONB,  -- ["Cloud Engineer", "DevOps", "SRE"]
  remote_preference VARCHAR(50),  -- "remote_only", "hybrid_ok", "any"
  salary_minimum INTEGER,
  salary_currency VARCHAR(3) DEFAULT 'USD',

  -- Filters & Blacklist
  companies_to_follow JSONB,  -- ["Google", "Amazon", "Microsoft"]
  companies_to_avoid JSONB,  -- ["Company A", "Company B"]

  -- Portfolio Links
  resume_url VARCHAR(500),
  github_url VARCHAR(500),
  linkedin_url VARCHAR(500),
  portfolio_url VARCHAR(500),

  -- Preferences
  email_notifications_enabled BOOLEAN DEFAULT TRUE,
  alert_frequency VARCHAR(50),  -- "immediate", "daily", "weekly"

  -- Metadata
  profile_completion_pct INTEGER DEFAULT 0,  -- 0-100
  last_active TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  INDEX idx_email (email),
  INDEX idx_location (current_location),
  INDEX idx_skills (skills),
  INDEX idx_created (created_at)
);
```

#### 3. Job Alerts Table

```sql
CREATE TABLE job_alerts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES user_profiles(id) ON DELETE CASCADE,

  -- Alert Information
  alert_name VARCHAR(255) NOT NULL,  -- "AWS Senior Engineer Jobs"
  description TEXT,

  -- Search Filters
  title_keywords JSONB,  -- ["Cloud Engineer", "DevOps"]
  company_names JSONB,  -- ["Google", "Amazon"]
  locations JSONB,  -- ["San Francisco", "New York", "Remote"]
  location_radius_miles INTEGER,

  -- Cloud Preferences
  cloud_platforms JSONB,  -- ["AWS", "GCP"]
  seniority_levels JSONB,  -- ["senior", "staff"]
  work_types JSONB,  -- ["remote", "hybrid"]

  -- Compensation
  salary_minimum INTEGER,
  salary_currency VARCHAR(3) DEFAULT 'USD',

  -- Special Filters
  relocation_required BOOLEAN DEFAULT FALSE,
  visa_sponsorship_required BOOLEAN DEFAULT FALSE,
  security_clearance_required BOOLEAN DEFAULT FALSE,

  -- Alert Settings
  alert_frequency VARCHAR(50),  -- "immediate", "daily_digest", "weekly"
  alert_method JSONB,  -- ["email", "in_app"]  (add SMS, push in V2)
  is_active BOOLEAN DEFAULT TRUE,
  send_digest_at TIME,  -- "09:00" for daily digest

  -- Metadata
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  last_triggered TIMESTAMP,
  total_matches_found INTEGER DEFAULT 0,

  INDEX idx_user (user_id),
  INDEX idx_active (is_active),
  INDEX idx_created (created_at)
);
```

#### 4. Saved Jobs Table

```sql
CREATE TABLE saved_jobs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES user_profiles(id) ON DELETE CASCADE,
  job_id UUID NOT NULL REFERENCES jobs(id) ON DELETE CASCADE,

  -- Status Tracking
  saved_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  unsaved_at TIMESTAMP,  -- NULL if still saved
  is_saved BOOLEAN DEFAULT TRUE,

  -- User Actions
  user_viewed BOOLEAN DEFAULT FALSE,
  viewed_at TIMESTAMP,
  user_applied BOOLEAN DEFAULT FALSE,
  applied_at TIMESTAMP,
  user_rejected BOOLEAN DEFAULT FALSE,

  -- Notes & Tags
  user_notes TEXT,
  tags JSONB,  -- ["great_company", "relocation", "high_salary"]
  rating INTEGER,  -- 1-5 stars

  -- Metadata
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  UNIQUE(user_id, job_id),
  INDEX idx_user (user_id),
  INDEX idx_saved (is_saved),
  INDEX idx_saved_at (saved_at)
);
```

#### 5. Alert Matches Table (Optional - for tracking)

```sql
CREATE TABLE alert_matches (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  alert_id UUID NOT NULL REFERENCES job_alerts(id) ON DELETE CASCADE,
  job_id UUID NOT NULL REFERENCES jobs(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES user_profiles(id),

  -- Match Quality
  match_score FLOAT,  -- 0.0 - 1.0
  match_reason TEXT,  -- Why this job matched the alert

  -- Email Tracking
  email_sent BOOLEAN DEFAULT FALSE,
  email_sent_at TIMESTAMP,
  email_opened BOOLEAN DEFAULT FALSE,
  email_opened_at TIMESTAMP,
  email_clicked BOOLEAN DEFAULT FALSE,
  email_clicked_at TIMESTAMP,

  -- Metadata
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  INDEX idx_alert (alert_id),
  INDEX idx_user (user_id),
  INDEX idx_created (created_at)
);
```

---

## DynamoDB Tables (Serverless Alternative)

For MVP, we use DynamoDB for user profiles and saved jobs (optional, or use PostgreSQL with snapshots):

### saved_jobs (DynamoDB)
```
Primary Key: user_id (Partition) + job_id (Sort)
Attributes:
- saved_at: timestamp
- user_notes: string
- tags: list
- is_saved: boolean
TTL: Never (persist indefinitely)
```

### user_profiles (DynamoDB)
```
Primary Key: user_id
Attributes:
- email: string (Global Secondary Index)
- skills: list
- locations: list
- preferences: map
```

---

## S3 JSON Caches

### jobs.json (Daily Updated)
```json
{
  "timestamp": "2025-10-31T14:11:00Z",
  "total_jobs": 1523,
  "jobs": [
    {
      "id": "uuid-1234",
      "title": "Senior Cloud Engineer",
      "company": "Acme Corp",
      "location": "San Francisco, CA",
      "work_type": "remote",
      "salary_min": 150000,
      "salary_max": 180000,
      "cloud_platforms": ["AWS", "GCP"],
      "seniority": "senior",
      "relocation_offered": true,
      "security_clearance_required": false
    },
    ...
  ]
}
```

### metrics.json (Daily Updated)
```json
{
  "timestamp": "2025-10-31T14:11:00Z",
  "total_jobs": 1523,
  "metrics": {
    "cloud_engineer_roles": 456,
    "cloud_devops_engineer_roles": 321,
    "cloud_ai_engineer_roles": 89,
    "roles_with_relocation": 234,
    "roles_with_security_clearance": 45
  },
  "ingestion": {
    "new_jobs_today": 12,
    "total_deduplicated": 1523,
    "sources": ["adzuna"],
    "execution_time_seconds": 735
  }
}
```

---

## API Endpoints (FastAPI)

### Jobs Search
```
GET /api/jobs/search
  Query Parameters:
    - q: string (search keyword)
    - cloud_platform: string (AWS, Azure, GCP)
    - seniority: string (junior, mid, senior, staff)
    - work_type: string (remote, hybrid, on_site)
    - salary_min: integer
    - salary_max: integer
    - relocation_available: boolean
    - security_clearance: boolean
    - page: integer
    - limit: integer (10, 25, 50)
  Response: { jobs: [...], total: 1523, page: 1 }
```

### Save Job
```
POST /api/jobs/{job_id}/save
  Body: { notes: string, tags: [...] }
  Response: { id: uuid, saved_at: timestamp }

DELETE /api/jobs/{job_id}/save
  Response: { status: "unsaved" }
```

### Create Alert
```
POST /api/alerts
  Body: {
    alert_name: string,
    title_keywords: [...],
    locations: [...],
    cloud_platforms: [...],
    salary_minimum: integer,
    alert_frequency: string
  }
  Response: { id: uuid, created_at: timestamp }
```

### Dashboard Metrics
```
GET /api/dashboard/metrics
  Response: {
    total_jobs: 1523,
    cloud_engineer_roles: 456,
    cloud_devops_engineer_roles: 321,
    cloud_ai_engineer_roles: 89,
    roles_with_relocation: 234,
    roles_with_security_clearance: 45,
    last_updated: timestamp
  }
```

---

## Lambda Functions

### 1. Ingestion Lambda (my-job-finder-ingestion)
**Trigger:** EventBridge (daily, 2 AM UTC)
**Duration:** ~15 minutes
**Flow:**
1. Start RDS from snapshot (1-2 min)
2. Connect to PostgreSQL
3. Fetch jobs from Adzuna API (5 min)
4. Parse & deduplicate (3 min)
5. Extract skills, relocation flags (3 min)
6. Update PostgreSQL
7. Generate metrics.json & jobs.json
8. Upload to S3
9. Create RDS snapshot
10. Stop RDS

### 2. Alert Processor Lambda (my-job-finder-alert-processor)
**Trigger:** Lambda event from Ingestion (after completion)
**Duration:** ~2-5 minutes
**Flow:**
1. Load user alerts from DynamoDB
2. For each alert, check new jobs
3. Calculate match scores
4. Generate email digest
5. Send via SES

### 3. RDS Lifecycle Lambda (my-job-finder-rds-lifecycle)
**Trigger:** Called by Ingestion Lambda
**Duration:** ~90 seconds
**Flow:**
1. Wait for RDS to be available
2. Run health checks
3. Stop RDS instance

---

## Data Flow Diagrams

### Daily Ingestion Flow
```
EventBridge Rule (2 AM UTC)
        ↓
Lambda: Start RDS
        ↓
RDS: Ready (1-2 min wait)
        ↓
Lambda: Fetch Adzuna API
        ↓
PostgreSQL: Validate & Parse
        ↓
Lambda: Deduplicate (check for duplicates)
        ↓
Lambda: Extract Skills/Flags (spaCy NLP)
        ↓
PostgreSQL: Insert new jobs
        ↓
Lambda: Generate metrics.json & jobs.json
        ↓
S3: Upload files
        ↓
Lambda: Create RDS snapshot
        ↓
Lambda: Stop RDS instance
        ↓
Alert Processor Lambda: Triggered
        ↓
DynamoDB: Load user alerts
        ↓
PostgreSQL: Check new jobs vs alerts
        ↓
SES: Send email digests
```

### Search Flow
```
User Query (Frontend)
        ↓
Frontend: Load jobs.json from S3 (cached)
        ↓
JavaScript: Filter by user criteria
        ↓
Frontend: Display results (<500ms)
```

### Save Job Flow
```
User Clicks Save
        ↓
Frontend: POST /api/jobs/{job_id}/save
        ↓
Lambda: Insert into DynamoDB
        ↓
Response: { saved_at: timestamp }
```

---

## Security Architecture

### API Security
- ✅ HTTPS/TLS for all endpoints
- ✅ API Gateway: Request rate limiting
- ✅ Lambda: Least privilege IAM roles
- ✅ Secrets Manager: API keys, database credentials

### Database Security
- ✅ RDS: Encryption at rest
- ✅ PostgreSQL: Strong password policy
- ✅ DynamoDB: Encryption at rest
- ✅ IAM: Only Lambda can access

### Data Protection
- ✅ No hardcoded secrets in code
- ✅ Environment variables: AWS Secrets Manager
- ✅ User passwords: bcrypt hashed (10 rounds minimum)
- ✅ JWT tokens: Signed, with expiration

### Compliance
- ✅ US jobs only (data residency)
- ✅ Public job data only (no personal info)
- ✅ GDPR-compliant deletion rights (future)
- ✅ No third-party data sharing

---

## Performance Optimization

### Frontend Performance
- S3 JSON caching: <100ms load time
- CloudFront CDN: Global edge caching
- React code splitting: Lazy load features
- Gzip compression: All responses

### Backend Performance
- PostgreSQL indexing: Fast full-text search
- Connection pooling: Reuse DB connections
- Lambda: Provisioned concurrency (if needed)
- CloudWatch: Performance monitoring

### Cost Optimization
- On-demand Lambda: Pay only when running
- RDS pause/resume: No standing charges
- S3 lifecycle: Delete old snapshots after 90 days
- CloudFront: Cache everything, minimize origin requests

---

## Monitoring & Logging

### CloudWatch Metrics
- Lambda execution time
- Lambda error rate
- RDS CPU, memory, connections
- S3 upload/download counts
- SES email send rate
- DynamoDB read/write capacity

### CloudWatch Logs
- Lambda: All function logs
- RDS: Slow query logs
- API Gateway: Request logs
- Application: JSON structured logs

### Alarms
- Cost overrun: Alert if >$50/month
- Lambda errors: Alert on failures
- RDS issues: Connection failures
- SES failures: Email delivery issues

---

## Scalability Notes

### Can Handle
- 10,000+ jobs indexed
- 10,000+ active users
- 100,000+ saved jobs
- 1,000+ alerts
- 50,000+ emails/month

### Bottlenecks
- Adzuna API rate limits (50 req/day free)
- RDS performance (upgrade instance type if needed)
- Lambda cold start (provisioned concurrency optional)
- S3 listing (use prefix for sharding if >100k jobs)

### Scaling Path
1. **MVP:** Current architecture (14/month)
2. **V1:** Add Elasticsearch, upgrade RDS ($400/month)
3. **V2:** Multi-region deployment, database sharding ($1000+/month)

---

This architecture prioritizes cost efficiency, simplicity, and reliability for MVP launch. All components are serverless, auto-scaling, and require minimal operational overhead.
