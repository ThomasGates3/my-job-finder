# Quick Start Guide - My Job Finder

## Project Status: Phase 1 (Foundation Complete ✅)

The project foundation has been completed with:
- ✅ Complete folder structure
- ✅ Comprehensive documentation
- ✅ Environment configuration templates
- ✅ Database schema design
- ✅ Architecture documentation

**Next Phase:** AWS Infrastructure + Backend Implementation (Weeks 2-4)

---

## Current Structure

```
my-job-finder/
├── README.md                 # Project overview (GitHub portfolio ready)
├── deployment.md             # Step-by-step deployment guide
├── roadmap.md                # Feature roadmap (MVP → V1 → V2)
├── QUICK_START.md            # This file
│
├── backend/
│   ├── requirements.txt       # Python dependencies
│   ├── .env.example           # Environment variables template
│   ├── app/                   # FastAPI application (to be created)
│   ├── lambda_functions/      # Lambda function code (to be created)
│   └── tests/                 # Unit tests (to be created)
│
├── frontend/
│   ├── package.json           # NPM dependencies
│   ├── .env.example           # Frontend env vars template
│   └── src/                   # React TypeScript app (to be created)
│
├── terraform/
│   ├── terraform.tfvars.example  # Terraform variables
│   └── *.tf files             # Infrastructure code (to be created)
│
├── docs/
│   └── ARCHITECTURE.md        # System design & database schema
│
└── .gitignore                 # Protects secrets & build artifacts
```

---

## Prerequisites

Before starting Phase 2, ensure you have:

### Required
- [x] AWS Account (with credentials configured)
- [x] Git repository initialized
- [x] Node.js 18+ installed
- [x] Python 3.11+ installed
- [x] Terraform 1.5+ installed

### Recommended
- [ ] Adzuna API credentials (free tier: https://www.adzuna.com/api)
- [ ] AWS CLI configured (`aws configure`)
- [ ] VSCode or IDE of choice

---

## Phase 2: Implementation Roadmap (Next Steps)

### Week 2: AWS Infrastructure (Terraform)

**Create Terraform files:**
1. `terraform/main.tf` - AWS provider, backend, variables
2. `terraform/variables.tf` - Input variable definitions
3. `terraform/outputs.tf` - Output values (endpoints, URLs)
4. `terraform/rds.tf` - PostgreSQL RDS configuration
5. `terraform/s3.tf` - S3 buckets (data, frontend)
6. `terraform/dynamodb.tf` - DynamoDB tables
7. `terraform/lambda.tf` - Lambda function definitions
8. `terraform/iam.tf` - IAM roles & policies
9. `terraform/eventbridge.tf` - Daily scheduler
10. `terraform/ses.tf` - Email configuration
11. `terraform/cloudfront.tf` - CDN distribution

**Deploy:**
```bash
cd terraform
terraform init
terraform plan -var-file=terraform.tfvars
terraform apply -auto-approve
```

### Week 3: Backend (FastAPI)

**Create Python backend:**
1. `backend/app/main.py` - FastAPI app initialization
2. `backend/app/database.py` - SQLAlchemy setup
3. `backend/app/models.py` - Job, Alert, SavedJob models
4. `backend/app/schemas.py` - Pydantic response schemas
5. `backend/app/routers/jobs.py` - Job search endpoints
6. `backend/app/routers/alerts.py` - Alert CRUD endpoints
7. `backend/app/routers/saved_jobs.py` - Save/unsave endpoints
8. `backend/lambda_functions/ingestion.py` - Daily job ingestion
9. `backend/lambda_functions/alert_processor.py` - Email alerts
10. Database migrations (Alembic)

**Test locally:**
```bash
cd backend
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```

### Week 4: Frontend (React)

**Create React app:**
1. `frontend/src/App.tsx` - Main app component
2. `frontend/src/pages/Home.tsx` - Job search page
3. `frontend/src/pages/SavedJobs.tsx` - Saved jobs page
4. `frontend/src/pages/Alerts.tsx` - Alert management
5. `frontend/src/components/SearchBar.tsx` - Search component
6. `frontend/src/components/FilterPanel.tsx` - Filters
7. `frontend/src/components/JobCard.tsx` - Job listing
8. `frontend/src/components/Dashboard.tsx` - Metrics tally
9. `frontend/src/services/s3Service.ts` - Fetch jobs from S3
10. `frontend/src/hooks/useJobSearch.ts` - Search logic

**Build & test:**
```bash
cd frontend
npm install
npm run dev  # Development server
npm run build  # Production build
```

---

## Key Files to Create (Priority Order)

### Immediate (This Week)
- [ ] `terraform/main.tf` - Provider setup
- [ ] `terraform/variables.tf` - Variable definitions
- [ ] `backend/app/main.py` - FastAPI app

### Week 2
- [ ] `terraform/rds.tf` - Database
- [ ] `terraform/s3.tf` - Storage
- [ ] `backend/app/models.py` - Database models
- [ ] `backend/lambda_functions/ingestion.py` - Job fetching

### Week 3
- [ ] `terraform/lambda.tf` - Lambda configuration
- [ ] `backend/app/routers/jobs.py` - API endpoints
- [ ] `frontend/package.json` (already created) - Dependencies

### Week 4
- [ ] `frontend/src/App.tsx` - React app
- [ ] `frontend/src/components/SearchBar.tsx` - Search UI
- [ ] `frontend/src/components/Dashboard.tsx` - Metrics display

---

## Configuration Setup

### Step 1: Create Environment Files

```bash
# Backend
cp backend/.env.example backend/.env.local
# Edit backend/.env.local with:
# - AWS credentials
# - Database password
# - Adzuna API keys

# Frontend
cp frontend/.env.example frontend/.env.local
# Edit frontend/.env.local with:
# - S3 bucket URLs
# - API endpoint

# Terraform
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
# Edit terraform/terraform.tfvars with:
# - AWS region
# - Database password
# - API credentials
```

### Step 2: Get Adzuna API Credentials

1. Visit https://www.adzuna.com/api
2. Sign up for free tier
3. Save `app_id` and `api_key`
4. Add to `.env.local`:
   ```env
   ADZUNA_APP_ID=your_app_id
   ADZUNA_API_KEY=your_api_key
   ```

### Step 3: Verify AWS Credentials

```bash
aws sts get-caller-identity
# Should show your AWS account info
```

---

## Development Workflow

### Local Development (Testing)

```bash
# Terminal 1: Backend (FastAPI)
cd backend
source venv/bin/activate
uvicorn app.main:app --reload
# Backend at http://localhost:8000

# Terminal 2: Frontend (React)
cd frontend
npm run dev
# Frontend at http://localhost:5173

# Terminal 3: Monitor logs
watch 'tail -f backend/logs/*.log'
```

### Push to Production (AWS)

```bash
# 1. Commit changes
git add -A
git commit -m "Feature: [description]"

# 2. Deploy infrastructure (if changed)
cd terraform
terraform apply -auto-approve

# 3. Deploy code (automated via GitHub Actions later)
git push origin main
# GitHub Actions will run tests + deploy automatically
```

---

## Testing Strategy

### Unit Tests

```bash
# Backend
cd backend
pytest tests/ -v --cov

# Frontend
cd frontend
npm test
```

### Integration Tests

```bash
# Test job ingestion
aws lambda invoke \
  --function-name my-job-finder-ingestion \
  --payload '{}' \
  /tmp/test_response.json

# Test API endpoints
curl http://localhost:8000/api/jobs/search?q=cloud+engineer
```

### End-to-End Tests

1. Deploy to AWS
2. Visit frontend URL
3. Search for jobs
4. Save a job
5. Create an alert
6. Check email receipt

---

## Documentation Reference

| File | Purpose |
|------|---------|
| **README.md** | Project overview, features, quick links |
| **deployment.md** | Step-by-step deployment guide for AWS |
| **roadmap.md** | Feature roadmap (MVP → V1 → V2) |
| **ARCHITECTURE.md** | System design, database schema, API specs |
| **.env.example** | Environment variable templates |
| **QUICK_START.md** | This file - implementation roadmap |

---

## Cost Tracking

### Monthly Budget

```
Expected MVP Costs:
├─ RDS Snapshots: $3
├─ Lambda: $0.10
├─ S3: $5
├─ DynamoDB: $1
├─ SES: $2
├─ CloudFront: $2
└─ Total: ~$14/month
```

### Monitor Costs

```bash
# View AWS billing
aws ce get-cost-and-usage \
  --time-period Start=2025-10-01,End=2025-10-31 \
  --granularity MONTHLY \
  --metrics UnblendedCost
```

---

## Common Commands

### Git

```bash
# View project structure
git log --oneline
git status

# Create feature branch (later)
git checkout -b feature/job-search

# Commit with conventional commits
git commit -m "feat: Add job search functionality"
```

### Terraform

```bash
# Initialize
terraform init

# Validate
terraform validate

# Plan
terraform plan -var-file=terraform.tfvars

# Apply
terraform apply -auto-approve

# Destroy
terraform destroy -auto-approve
```

### Backend

```bash
# Virtual environment
python -m venv venv
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Run locally
uvicorn app.main:app --reload

# Run tests
pytest tests/ -v
```

### Frontend

```bash
# Install dependencies
npm install

# Development server
npm run dev

# Production build
npm run build

# Preview build
npm run preview

# Run tests
npm test
```

---

## Troubleshooting

### Terraform Issues

**Error: "Access Denied"**
```bash
# Verify AWS credentials
aws sts get-caller-identity
aws configure  # Re-enter credentials
```

**Error: "No valid credential sources found"**
```bash
export AWS_PROFILE=default
aws sts get-caller-identity
```

### Backend Issues

**Error: "ModuleNotFoundError"**
```bash
# Activate virtual environment
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt
```

**Error: "Database connection failed"**
```bash
# Check PostgreSQL is running
psql -h your-rds-endpoint -U postgres
```

### Frontend Issues

**Error: "npm ERR! ERESOLVE unable to resolve"**
```bash
# Use legacy peer dependencies
npm install --legacy-peer-deps
```

**Error: "VITE not found"**
```bash
# Install dev dependencies
npm install
```

---

## Next Milestones

### MVP (Target: Dec 2025)
- [ ] Week 2: AWS infrastructure deployed ✓
- [ ] Week 3: Backend API working ✓
- [ ] Week 4: Frontend operational ✓
- [ ] Week 5-6: Alerts & metrics dashboard ✓
- [ ] Week 7-8: Testing & optimization ✓
- [ ] Week 9-10: Launch & feedback ✓

### V1 (Target: Mar 2026)
- [ ] User authentication (email/password, OAuth)
- [ ] BERT semantic job matching
- [ ] Elasticsearch full-text search
- [ ] Advanced analytics dashboard

### V2 (Target: Jun 2026)
- [ ] React Native mobile app
- [ ] Map visualization
- [ ] Employer dashboard
- [ ] Resume parsing

---

## Getting Help

**Documentation:**
- Architecture: See `docs/ARCHITECTURE.md`
- Deployment: See `deployment.md`
- Roadmap: See `roadmap.md`

**AWS Resources:**
- RDS: https://console.aws.amazon.com/rds
- Lambda: https://console.aws.amazon.com/lambda
- S3: https://console.aws.amazon.com/s3

**Third-party APIs:**
- Adzuna: https://www.adzuna.com/api

---

## Key Reminders

✅ **Never hardcode secrets** - Use `.env.local` or AWS Secrets Manager
✅ **Test locally first** - Run `npm run dev` & `uvicorn` before deploying
✅ **Commit frequently** - Small, focused commits with clear messages
✅ **Monitor costs** - AWS can surprise! Check billing weekly
✅ **Document decisions** - Update roadmap as you learn

---

## Current Progress

```
Foundation (Phase 1) ████████████████████ 100% ✅
  └─ Docs, structure, templates complete

Infrastructure (Phase 2) ░░░░░░░░░░░░░░░░░░░░  0% ⏳
  └─ Terraform code (pending)

Backend (Phase 2) ░░░░░░░░░░░░░░░░░░░░  0% ⏳
  └─ FastAPI + Lambda (pending)

Frontend (Phase 3) ░░░░░░░░░░░░░░░░░░░░  0% ⏳
  └─ React app (pending)

MVP Launch 🚀 ────────────────────────────────────────
```

**Last Updated:** October 31, 2025
**Next Review:** November 7, 2025 (End of Phase 2)

---

**Ready to start Phase 2? Begin with `terraform/main.tf` - the entry point for AWS infrastructure! 🚀**
