import { FiChevronDown, FiX } from 'react-icons/fi';
import { JobFilters } from '../types/index';

interface FilterPanelProps {
  filters: JobFilters;
  onFilterChange: (filters: Partial<JobFilters>) => void;
  onClearFilters: () => void;
  totalJobs: number;
  filteredCount: number;
}

export function FilterPanel({
  filters,
  onFilterChange,
  onClearFilters,
  totalJobs,
  filteredCount,
}: FilterPanelProps) {
  const cloudPlatforms = ['AWS', 'Azure', 'GCP', 'multi-cloud'];
  const seniorityLevels = ['junior', 'mid', 'senior', 'staff'];
  const workTypes = ['remote', 'hybrid', 'on_site'];

  return (
    <div className="bg-white rounded-lg border border-gray-200 p-6">
      <div className="flex items-center justify-between mb-6">
        <h2 className="text-lg font-semibold text-gray-900">Filters</h2>
        {(Object.keys(filters).length > 0) && (
          <button
            onClick={onClearFilters}
            className="flex items-center gap-1 text-sm text-blue-600 hover:text-blue-700"
          >
            <FiX className="w-4 h-4" />
            Clear all
          </button>
        )}
      </div>

      <div className="space-y-6">
        {/* Cloud Platform Filter */}
        <div>
          <label className="block text-sm font-medium text-gray-700 mb-3">
            Cloud Platform
          </label>
          <div className="space-y-2">
            <label className="flex items-center">
              <input
                type="checkbox"
                checked={!filters.cloud_platform || filters.cloud_platform === 'all'}
                onChange={() => onFilterChange({ cloud_platform: undefined })}
                className="w-4 h-4 text-blue-600 rounded"
              />
              <span className="ml-3 text-sm text-gray-700">All Platforms</span>
            </label>
            {cloudPlatforms.map((platform) => (
              <label key={platform} className="flex items-center">
                <input
                  type="checkbox"
                  checked={filters.cloud_platform === platform}
                  onChange={() => onFilterChange({ cloud_platform: platform })}
                  className="w-4 h-4 text-blue-600 rounded"
                />
                <span className="ml-3 text-sm text-gray-700">{platform}</span>
              </label>
            ))}
          </div>
        </div>

        {/* Seniority Filter */}
        <div>
          <label className="block text-sm font-medium text-gray-700 mb-3">
            Seniority Level
          </label>
          <div className="space-y-2">
            <label className="flex items-center">
              <input
                type="checkbox"
                checked={!filters.seniority}
                onChange={() => onFilterChange({ seniority: undefined })}
                className="w-4 h-4 text-blue-600 rounded"
              />
              <span className="ml-3 text-sm text-gray-700">All Levels</span>
            </label>
            {seniorityLevels.map((level) => (
              <label key={level} className="flex items-center">
                <input
                  type="checkbox"
                  checked={filters.seniority === level}
                  onChange={() => onFilterChange({ seniority: level })}
                  className="w-4 h-4 text-blue-600 rounded"
                />
                <span className="ml-3 text-sm text-gray-700 capitalize">
                  {level}
                </span>
              </label>
            ))}
          </div>
        </div>

        {/* Work Type Filter */}
        <div>
          <label className="block text-sm font-medium text-gray-700 mb-3">
            Work Type
          </label>
          <div className="space-y-2">
            <label className="flex items-center">
              <input
                type="checkbox"
                checked={!filters.work_type}
                onChange={() => onFilterChange({ work_type: undefined })}
                className="w-4 h-4 text-blue-600 rounded"
              />
              <span className="ml-3 text-sm text-gray-700">All Types</span>
            </label>
            {workTypes.map((type) => (
              <label key={type} className="flex items-center">
                <input
                  type="checkbox"
                  checked={filters.work_type === type}
                  onChange={() => onFilterChange({ work_type: type })}
                  className="w-4 h-4 text-blue-600 rounded"
                />
                <span className="ml-3 text-sm text-gray-700 capitalize">
                  {type.replace('_', ' ')}
                </span>
              </label>
            ))}
          </div>
        </div>

        {/* Salary Range Filter */}
        <div>
          <label className="block text-sm font-medium text-gray-700 mb-3">
            Salary Range (USD)
          </label>
          <div className="space-y-3">
            <input
              type="number"
              placeholder="Min salary"
              value={filters.salary_min || ''}
              onChange={(e) =>
                onFilterChange({
                  salary_min: e.target.value ? parseInt(e.target.value) : undefined,
                })
              }
              className="w-full px-3 py-2 border border-gray-200 rounded-md text-sm"
            />
            <input
              type="number"
              placeholder="Max salary"
              value={filters.salary_max || ''}
              onChange={(e) =>
                onFilterChange({
                  salary_max: e.target.value ? parseInt(e.target.value) : undefined,
                })
              }
              className="w-full px-3 py-2 border border-gray-200 rounded-md text-sm"
            />
          </div>
        </div>

        {/* Special Filters */}
        <div className="pt-4 border-t border-gray-200 space-y-3">
          <label className="flex items-center">
            <input
              type="checkbox"
              checked={filters.relocation_available || false}
              onChange={(e) =>
                onFilterChange({ relocation_available: e.target.checked || undefined })
              }
              className="w-4 h-4 text-green-600 rounded"
            />
            <span className="ml-3 text-sm text-gray-700">
              🏠 Relocation Available
            </span>
          </label>
          <label className="flex items-center">
            <input
              type="checkbox"
              checked={filters.security_clearance || false}
              onChange={(e) =>
                onFilterChange({ security_clearance: e.target.checked || undefined })
              }
              className="w-4 h-4 text-purple-600 rounded"
            />
            <span className="ml-3 text-sm text-gray-700">
              🔐 Security Clearance Available
            </span>
          </label>
        </div>
      </div>

      {/* Results count */}
      <div className="mt-6 pt-6 border-t border-gray-200">
        <p className="text-sm text-gray-600">
          <span className="font-semibold text-gray-900">{filteredCount}</span> of{' '}
          <span className="font-semibold text-gray-900">{totalJobs}</span> jobs
        </p>
      </div>
    </div>
  );
}
