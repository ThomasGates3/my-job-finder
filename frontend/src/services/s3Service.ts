import { Job, DashboardMetrics } from '../types/index';

const S3_JOBS_URL = import.meta.env.VITE_S3_JOBS_JSON_URL ||
  'https://my-job-finder-data-bucket.s3.us-east-1.amazonaws.com/jobs.json';

const S3_METRICS_URL = import.meta.env.VITE_S3_METRICS_JSON_URL ||
  'https://my-job-finder-data-bucket.s3.us-east-1.amazonaws.com/metrics.json';

/**
 * Fetch all jobs from S3 JSON cache
 * Client-side filtering for instant search (<500ms)
 */
export async function fetchJobsFromS3(): Promise<Job[]> {
  try {
    const response = await fetch(S3_JOBS_URL, {
      headers: {
        'Accept': 'application/json',
      },
    });

    if (!response.ok) {
      throw new Error(`Failed to fetch jobs: ${response.statusText}`);
    }

    const data = await response.json();
    return data.jobs || [];
  } catch (error) {
    console.error('Error fetching jobs from S3:', error);
    return [];
  }
}

/**
 * Fetch dashboard metrics from S3
 */
export async function fetchMetricsFromS3(): Promise<DashboardMetrics | null> {
  try {
    const response = await fetch(S3_METRICS_URL, {
      headers: {
        'Accept': 'application/json',
      },
    });

    if (!response.ok) {
      throw new Error(`Failed to fetch metrics: ${response.statusText}`);
    }

    const data = await response.json();
    return data;
  } catch (error) {
    console.error('Error fetching metrics from S3:', error);
    return null;
  }
}

/**
 * Search and filter jobs locally (client-side)
 * Provides instant results without backend calls
 */
export function filterJobs(
  jobs: Job[],
  searchTerm: string = '',
  filters: {
    cloudPlatform?: string;
    seniority?: string;
    workType?: string;
    salaryMin?: number;
    salaryMax?: number;
    relocationOnly?: boolean;
    securityClearanceOnly?: boolean;
  } = {}
): Job[] {
  return jobs.filter((job) => {
    // Search term (title, company, description)
    if (searchTerm) {
      const term = searchTerm.toLowerCase();
      const matchesSearch =
        job.title.toLowerCase().includes(term) ||
        job.company.toLowerCase().includes(term) ||
        job.description.toLowerCase().includes(term);
      if (!matchesSearch) return false;
    }

    // Cloud platform filter
    if (filters.cloudPlatform && filters.cloudPlatform !== 'all') {
      if (!job.cloud_platforms.includes(filters.cloudPlatform)) return false;
    }

    // Seniority filter
    if (filters.seniority && filters.seniority !== 'all') {
      if (job.seniority_level !== filters.seniority) return false;
    }

    // Work type filter
    if (filters.workType && filters.workType !== 'all') {
      if (job.work_type !== filters.workType) return false;
    }

    // Salary range filter
    if (filters.salaryMin && job.salary_max < filters.salaryMin) return false;
    if (filters.salaryMax && job.salary_min > filters.salaryMax) return false;

    // Relocation filter
    if (filters.relocationOnly && !job.relocation_offered) return false;

    // Security clearance filter
    if (filters.securityClearanceOnly && !job.security_clearance_required)
      return false;

    return true;
  });
}

/**
 * Save a job to local storage (temporary)
 * In V1, will be saved to DynamoDB
 */
export function saveJobLocally(jobId: string): void {
  const saved = JSON.parse(localStorage.getItem('savedJobs') || '[]');
  if (!saved.includes(jobId)) {
    saved.push(jobId);
    localStorage.setItem('savedJobs', JSON.stringify(saved));
  }
}

/**
 * Remove a job from local storage
 */
export function removeJobLocally(jobId: string): void {
  const saved = JSON.parse(localStorage.getItem('savedJobs') || '[]');
  const filtered = saved.filter((id: string) => id !== jobId);
  localStorage.setItem('savedJobs', JSON.stringify(filtered));
}

/**
 * Get saved jobs from local storage
 */
export function getSavedJobsLocally(): string[] {
  return JSON.parse(localStorage.getItem('savedJobs') || '[]');
}

/**
 * Check if a job is saved
 */
export function isJobSaved(jobId: string): boolean {
  const saved = getSavedJobsLocally();
  return saved.includes(jobId);
}
