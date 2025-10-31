import { useState, useEffect } from 'react';
import { Job, JobFilters } from '../types/index';
import { fetchJobsFromS3, filterJobs } from '../services/s3Service';

export function useJobSearch(initialFilters: JobFilters = {}) {
  const [jobs, setJobs] = useState<Job[]>([]);
  const [filteredJobs, setFilteredJobs] = useState<Job[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [filters, setFilters] = useState<JobFilters>(initialFilters);
  const [searchTerm, setSearchTerm] = useState('');

  // Fetch jobs from S3 on mount
  useEffect(() => {
    loadJobs();
  }, []);

  // Update filtered jobs when jobs or filters change
  useEffect(() => {
    const filtered = filterJobs(jobs, searchTerm, {
      cloudPlatform: filters.cloud_platform,
      seniority: filters.seniority,
      workType: filters.work_type,
      salaryMin: filters.salary_min,
      salaryMax: filters.salary_max,
      relocationOnly: filters.relocation_available,
      securityClearanceOnly: filters.security_clearance,
    });
    setFilteredJobs(filtered);
  }, [jobs, filters, searchTerm]);

  async function loadJobs() {
    setLoading(true);
    setError(null);
    try {
      const data = await fetchJobsFromS3();
      setJobs(data);
    } catch (err) {
      const message = err instanceof Error ? err.message : 'Failed to load jobs';
      setError(message);
      console.error('Error loading jobs:', err);
    } finally {
      setLoading(false);
    }
  }

  function updateFilters(newFilters: Partial<JobFilters>) {
    setFilters((prev) => ({ ...prev, ...newFilters }));
  }

  function clearFilters() {
    setFilters({});
    setSearchTerm('');
  }

  function updateSearch(term: string) {
    setSearchTerm(term);
  }

  return {
    jobs: filteredJobs,
    totalJobs: jobs.length,
    filteredCount: filteredJobs.length,
    loading,
    error,
    filters,
    searchTerm,
    updateFilters,
    updateSearch,
    clearFilters,
    reloadJobs: loadJobs,
  };
}
