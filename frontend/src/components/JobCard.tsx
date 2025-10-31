import { FiBookmark, FiMapPin, FiDollarSign, FiExternalLink } from 'react-icons/fi';
import { Job } from '../types/index';

interface JobCardProps {
  job: Job;
  isSaved: boolean;
  onSaveClick: () => void;
}

export function JobCard({ job, isSaved, onSaveClick }: JobCardProps) {
  const formatSalary = (min: number, max: number) => {
    if (!min && !max) return 'Salary not specified';
    if (!min) return `Up to $${max.toLocaleString()}`;
    if (!max) return `From $${min.toLocaleString()}`;
    return `$${min.toLocaleString()} - $${max.toLocaleString()}`;
  };

  const getWorkTypeColor = (type: string) => {
    switch (type) {
      case 'remote':
        return 'bg-green-100 text-green-800';
      case 'hybrid':
        return 'bg-blue-100 text-blue-800';
      case 'on_site':
        return 'bg-orange-100 text-orange-800';
      default:
        return 'bg-gray-100 text-gray-800';
    }
  };

  const getSeniorityColor = (level: string) => {
    switch (level) {
      case 'junior':
        return 'bg-blue-50 text-blue-700';
      case 'mid':
        return 'bg-purple-50 text-purple-700';
      case 'senior':
        return 'bg-orange-50 text-orange-700';
      case 'staff':
        return 'bg-red-50 text-red-700';
      default:
        return 'bg-gray-50 text-gray-700';
    }
  };

  return (
    <div className="bg-white rounded-lg border border-gray-200 hover:border-blue-300 hover:shadow-lg transition-all p-6">
      {/* Header */}
      <div className="flex items-start justify-between mb-4">
        <div className="flex-1">
          <h3 className="text-lg font-semibold text-gray-900 mb-1">
            {job.title}
          </h3>
          <p className="text-sm text-gray-600">{job.company}</p>
        </div>
        <button
          onClick={onSaveClick}
          className={`p-2 rounded-lg transition-colors ${
            isSaved
              ? 'bg-blue-100 text-blue-600'
              : 'bg-gray-100 text-gray-400 hover:text-gray-600'
          }`}
          title={isSaved ? 'Remove from saved' : 'Save job'}
        >
          <FiBookmark
            className="w-5 h-5"
            fill={isSaved ? 'currentColor' : 'none'}
          />
        </button>
      </div>

      {/* Badges */}
      <div className="flex flex-wrap gap-2 mb-4">
        <span className={`px-3 py-1 rounded-full text-xs font-medium ${getWorkTypeColor(job.work_type)}`}>
          {job.work_type.replace('_', ' ')}
        </span>
        <span className={`px-3 py-1 rounded-full text-xs font-medium ${getSeniorityColor(job.seniority_level)}`}>
          {job.seniority_level}
        </span>
        {job.relocation_offered && (
          <span className="px-3 py-1 rounded-full text-xs font-medium bg-green-100 text-green-800">
            🏠 Relocation
          </span>
        )}
        {job.security_clearance_required && (
          <span className="px-3 py-1 rounded-full text-xs font-medium bg-purple-100 text-purple-800">
            🔐 Security Clearance
          </span>
        )}
      </div>

      {/* Info Grid */}
      <div className="space-y-3 mb-4 py-4 border-y border-gray-200">
        {/* Location */}
        <div className="flex items-center gap-2 text-sm text-gray-600">
          <FiMapPin className="w-4 h-4 flex-shrink-0 text-gray-400" />
          <span>{job.location}</span>
        </div>

        {/* Salary */}
        <div className="flex items-center gap-2 text-sm text-gray-600">
          <FiDollarSign className="w-4 h-4 flex-shrink-0 text-gray-400" />
          <span>{formatSalary(job.salary_min, job.salary_max)}</span>
        </div>
      </div>

      {/* Cloud Platforms */}
      {job.cloud_platforms.length > 0 && (
        <div className="mb-4">
          <p className="text-xs font-medium text-gray-700 mb-2">Cloud Platforms</p>
          <div className="flex flex-wrap gap-2">
            {job.cloud_platforms.map((platform) => (
              <span
                key={platform}
                className="px-2 py-1 rounded-md bg-gray-100 text-gray-700 text-xs"
              >
                {platform}
              </span>
            ))}
          </div>
        </div>
      )}

      {/* Skills */}
      {job.required_skills.length > 0 && (
        <div className="mb-4">
          <p className="text-xs font-medium text-gray-700 mb-2">Required Skills</p>
          <div className="flex flex-wrap gap-2">
            {job.required_skills.slice(0, 5).map((skill) => (
              <span
                key={skill}
                className="px-2 py-1 rounded-md bg-blue-50 text-blue-700 text-xs"
              >
                {skill}
              </span>
            ))}
            {job.required_skills.length > 5 && (
              <span className="px-2 py-1 text-xs text-gray-600">
                +{job.required_skills.length - 5} more
              </span>
            )}
          </div>
        </div>
      )}

      {/* Description Preview */}
      <p className="text-sm text-gray-600 mb-4 line-clamp-3">
        {job.description}
      </p>

      {/* Posted Date & Apply */}
      <div className="flex items-center justify-between pt-4 border-t border-gray-200">
        <p className="text-xs text-gray-500">
          Posted {new Date(job.posted_date).toLocaleDateString()}
        </p>
        <a
          href={job.url}
          target="_blank"
          rel="noopener noreferrer"
          className="flex items-center gap-2 px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition-colors text-sm font-medium"
        >
          View Job <FiExternalLink className="w-4 h-4" />
        </a>
      </div>
    </div>
  );
}
