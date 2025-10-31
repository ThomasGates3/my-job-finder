import { useState } from 'react';
import { FiHome, FiBookmark, FiBell, FiLogOut } from 'react-icons/fi';
import { SearchBar } from './components/SearchBar';
import { FilterPanel } from './components/FilterPanel';
import { JobCard } from './components/JobCard';
import { Dashboard } from './components/Dashboard';
import { useJobSearch } from './hooks/useJobSearch';
import { isJobSaved, saveJobLocally, removeJobLocally } from './services/s3Service';

type PageType = 'search' | 'saved' | 'alerts' | 'dashboard';

function App() {
  const [currentPage, setCurrentPage] = useState<PageType>('search');
  const [savedJobIds, setSavedJobIds] = useState<string[]>(() => {
    return JSON.parse(localStorage.getItem('savedJobs') || '[]');
  });

  const {
    jobs,
    totalJobs,
    filteredCount,
    loading,
    error,
    filters,
    searchTerm,
    updateFilters,
    updateSearch,
    clearFilters,
  } = useJobSearch();

  const handleSaveJob = (jobId: string) => {
    if (isJobSaved(jobId)) {
      removeJobLocally(jobId);
      setSavedJobIds((prev) => prev.filter((id) => id !== jobId));
    } else {
      saveJobLocally(jobId);
      setSavedJobIds((prev) => [...prev, jobId]);
    }
  };

  const savedJobs = jobs.filter((job) => savedJobIds.includes(job.id));

  return (
    <div className="min-h-screen bg-gray-50">
      {/* Header */}
      <header className="sticky top-0 z-40 bg-white border-b border-gray-200 shadow-sm">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4">
          <div className="flex items-center justify-between">
            <div className="flex items-center gap-3">
              <div className="text-2xl font-bold text-blue-600">💼</div>
              <h1 className="text-2xl font-bold text-gray-900">My Job Finder</h1>
            </div>
            <p className="hidden sm:block text-sm text-gray-600">
              Find your perfect cloud engineering role
            </p>
          </div>
        </div>
      </header>

      {/* Navigation Tabs */}
      <div className="bg-white border-b border-gray-200">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <nav className="flex gap-8 overflow-x-auto">
            <button
              onClick={() => setCurrentPage('search')}
              className={`py-4 px-1 border-b-2 font-medium text-sm transition-colors whitespace-nowrap ${
                currentPage === 'search'
                  ? 'border-blue-600 text-blue-600'
                  : 'border-transparent text-gray-600 hover:text-gray-900'
              }`}
            >
              <FiHome className="inline-block w-4 h-4 mr-2" />
              Job Search
            </button>
            <button
              onClick={() => setCurrentPage('saved')}
              className={`py-4 px-1 border-b-2 font-medium text-sm transition-colors whitespace-nowrap ${
                currentPage === 'saved'
                  ? 'border-blue-600 text-blue-600'
                  : 'border-transparent text-gray-600 hover:text-gray-900'
              }`}
            >
              <FiBookmark className="inline-block w-4 h-4 mr-2" />
              Saved ({savedJobIds.length})
            </button>
            <button
              onClick={() => setCurrentPage('alerts')}
              className={`py-4 px-1 border-b-2 font-medium text-sm transition-colors whitespace-nowrap ${
                currentPage === 'alerts'
                  ? 'border-blue-600 text-blue-600'
                  : 'border-transparent text-gray-600 hover:text-gray-900'
              }`}
            >
              <FiBell className="inline-block w-4 h-4 mr-2" />
              Alerts (Coming Soon)
            </button>
            <button
              onClick={() => setCurrentPage('dashboard')}
              className={`py-4 px-1 border-b-2 font-medium text-sm transition-colors whitespace-nowrap ${
                currentPage === 'dashboard'
                  ? 'border-blue-600 text-blue-600'
                  : 'border-transparent text-gray-600 hover:text-gray-900'
              }`}
            >
              📊 Dashboard
            </button>
          </nav>
        </div>
      </div>

      {/* Main Content */}
      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        {currentPage === 'search' && (
          <div className="space-y-6">
            {/* Search Bar */}
            <SearchBar
              value={searchTerm}
              onChange={updateSearch}
              onClear={() => {
                updateSearch('');
                clearFilters();
              }}
            />

            {/* Content Grid */}
            <div className="grid grid-cols-1 lg:grid-cols-4 gap-6">
              {/* Filters Sidebar */}
              <div className="lg:col-span-1">
                <FilterPanel
                  filters={filters}
                  onFilterChange={updateFilters}
                  onClearFilters={clearFilters}
                  totalJobs={totalJobs}
                  filteredCount={filteredCount}
                />
              </div>

              {/* Jobs List */}
              <div className="lg:col-span-3">
                {error && (
                  <div className="bg-red-50 border border-red-200 rounded-lg p-4 text-red-700">
                    Error loading jobs: {error}
                  </div>
                )}

                {loading && (
                  <div className="text-center py-12">
                    <div className="animate-spin w-8 h-8 border-4 border-blue-200 border-t-blue-600 rounded-full mx-auto"></div>
                    <p className="text-gray-600 mt-4">Loading jobs...</p>
                  </div>
                )}

                {!loading && jobs.length === 0 && !error && (
                  <div className="text-center py-12 bg-white rounded-lg border border-gray-200">
                    <p className="text-gray-600">
                      No jobs found matching your criteria
                    </p>
                  </div>
                )}

                {!loading && jobs.length > 0 && (
                  <div className="space-y-4">
                    <p className="text-sm text-gray-600 font-medium">
                      Showing {jobs.length} of {filteredCount} jobs
                    </p>
                    {jobs.map((job) => (
                      <JobCard
                        key={job.id}
                        job={job}
                        isSaved={savedJobIds.includes(job.id)}
                        onSaveClick={() => handleSaveJob(job.id)}
                      />
                    ))}
                  </div>
                )}
              </div>
            </div>
          </div>
        )}

        {currentPage === 'saved' && (
          <div className="space-y-6">
            <h2 className="text-2xl font-bold text-gray-900">Saved Jobs</h2>
            {savedJobs.length === 0 ? (
              <div className="text-center py-12 bg-white rounded-lg border border-gray-200">
                <FiBookmark className="w-12 h-12 text-gray-400 mx-auto mb-4" />
                <p className="text-gray-600 mb-2">No saved jobs yet</p>
                <button
                  onClick={() => setCurrentPage('search')}
                  className="text-blue-600 hover:text-blue-700 font-medium"
                >
                  Browse jobs
                </button>
              </div>
            ) : (
              <div className="space-y-4">
                {savedJobs.map((job) => (
                  <JobCard
                    key={job.id}
                    job={job}
                    isSaved={true}
                    onSaveClick={() => handleSaveJob(job.id)}
                  />
                ))}
              </div>
            )}
          </div>
        )}

        {currentPage === 'alerts' && (
          <div className="text-center py-12 bg-white rounded-lg border border-gray-200">
            <FiBell className="w-12 h-12 text-gray-400 mx-auto mb-4" />
            <h2 className="text-xl font-bold text-gray-900 mb-2">
              Smart Alerts Coming Soon
            </h2>
            <p className="text-gray-600 mb-4">
              Set up custom alerts to get notified about jobs matching your criteria
            </p>
            <p className="text-sm text-gray-500">Feature launching in V1</p>
          </div>
        )}

        {currentPage === 'dashboard' && (
          <Dashboard />
        )}
      </main>

      {/* Footer */}
      <footer className="bg-gray-900 text-gray-400 py-8 mt-12 border-t border-gray-800">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="grid grid-cols-1 md:grid-cols-3 gap-8 mb-8">
            <div>
              <h3 className="text-white font-semibold mb-4">My Job Finder</h3>
              <p className="text-sm">
                Find your perfect cloud engineering role with intelligent job matching
              </p>
            </div>
            <div>
              <h3 className="text-white font-semibold mb-4">Features</h3>
              <ul className="space-y-2 text-sm">
                <li><a href="#" className="hover:text-white">Job Search</a></li>
                <li><a href="#" className="hover:text-white">Smart Filters</a></li>
                <li><a href="#" className="hover:text-white">Save Jobs</a></li>
                <li><a href="#" className="hover:text-white">Analytics</a></li>
              </ul>
            </div>
            <div>
              <h3 className="text-white font-semibold mb-4">Support</h3>
              <ul className="space-y-2 text-sm">
                <li><a href="#" className="hover:text-white">Documentation</a></li>
                <li><a href="#" className="hover:text-white">Contact</a></li>
                <li><a href="#" className="hover:text-white">Privacy</a></li>
              </ul>
            </div>
          </div>
          <div className="border-t border-gray-800 pt-8">
            <p className="text-sm text-center">
              © 2025 My Job Finder. Find your next opportunity.
            </p>
          </div>
        </div>
      </footer>
    </div>
  );
}

export default App;
