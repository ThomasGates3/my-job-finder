// Job Types
export interface Job {
  id: string;
  title: string;
  company: string;
  description: string;
  location: string;
  work_type: 'remote' | 'hybrid' | 'on_site';
  salary_min: number;
  salary_max: number;
  cloud_platforms: string[];
  required_skills: string[];
  seniority_level: 'junior' | 'mid' | 'senior' | 'staff';
  relocation_offered: boolean;
  security_clearance_required: boolean;
  url: string;
  posted_date: string;
}

export interface JobsResponse {
  jobs: Job[];
  total: number;
  page: number;
}

// Filter Types
export interface JobFilters {
  q?: string;
  cloud_platform?: string;
  seniority?: string;
  work_type?: string;
  salary_min?: number;
  salary_max?: number;
  relocation_available?: boolean;
  security_clearance?: boolean;
  page?: number;
  limit?: number;
}

// Dashboard Types
export interface DashboardMetrics {
  timestamp: string;
  total_jobs: number;
  metrics: {
    cloud_engineer_roles: number;
    cloud_devops_engineer_roles: number;
    cloud_ai_engineer_roles: number;
    roles_with_relocation: number;
    roles_with_security_clearance: number;
  };
  ingestion: {
    new_jobs_today: number;
    sources: string[];
    execution_time_seconds: number;
  };
}

// Saved Job Types
export interface SavedJob {
  id: string;
  user_id?: string;
  job_id: string;
  saved_at: string;
  user_notes?: string;
  tags?: string[];
  is_saved: boolean;
}

// Alert Types
export interface JobAlert {
  id: string;
  alert_name: string;
  title_keywords?: string[];
  locations?: string[];
  cloud_platforms?: string[];
  salary_minimum?: number;
  relocation_required?: boolean;
  security_clearance_required?: boolean;
  alert_frequency: 'immediate' | 'daily_digest' | 'weekly';
  is_active: boolean;
  created_at: string;
}

// User Profile Types
export interface UserProfile {
  id: string;
  email: string;
  primary_cloud: string;
  skills: string[];
  years_experience: number;
  current_location: string;
  willing_to_relocate: boolean;
  preferred_locations: string[];
  seniority_level: string;
}
