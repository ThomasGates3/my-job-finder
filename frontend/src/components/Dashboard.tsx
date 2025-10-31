import { useEffect, useState } from 'react';
import { FiTrendingUp, FiUsers, FiRefreshCw } from 'react-icons/fi';
import { DashboardMetrics } from '../types/index';
import { fetchMetricsFromS3 } from '../services/s3Service';

export function Dashboard() {
  const [metrics, setMetrics] = useState<DashboardMetrics | null>(null);
  const [loading, setLoading] = useState(false);
  const [lastUpdated, setLastUpdated] = useState<string | null>(null);

  useEffect(() => {
    loadMetrics();
    // Refresh metrics every 5 minutes
    const interval = setInterval(loadMetrics, 5 * 60 * 1000);
    return () => clearInterval(interval);
  }, []);

  async function loadMetrics() {
    setLoading(true);
    try {
      const data = await fetchMetricsFromS3();
      if (data) {
        setMetrics(data);
        setLastUpdated(new Date(data.timestamp).toLocaleTimeString());
      }
    } catch (error) {
      console.error('Error loading metrics:', error);
    } finally {
      setLoading(false);
    }
  }

  if (!metrics) {
    return (
      <div className="bg-white rounded-lg border border-gray-200 p-8">
        <p className="text-center text-gray-500">Loading metrics...</p>
      </div>
    );
  }

  const metricCards = [
    {
      label: 'Total Cloud Engineer Roles',
      value: metrics.metrics.cloud_engineer_roles,
      icon: FiTrendingUp,
      color: 'bg-blue-50 text-blue-600',
      borderColor: 'border-blue-200',
    },
    {
      label: 'Cloud DevOps Engineer Roles',
      value: metrics.metrics.cloud_devops_engineer_roles,
      icon: FiUsers,
      color: 'bg-purple-50 text-purple-600',
      borderColor: 'border-purple-200',
    },
    {
      label: 'Cloud AI Engineer Roles',
      value: metrics.metrics.cloud_ai_engineer_roles,
      icon: FiTrendingUp,
      color: 'bg-orange-50 text-orange-600',
      borderColor: 'border-orange-200',
    },
    {
      label: 'Roles with Relocation',
      value: metrics.metrics.roles_with_relocation,
      icon: FiTrendingUp,
      color: 'bg-green-50 text-green-600',
      borderColor: 'border-green-200',
    },
    {
      label: 'Roles with Security Clearance',
      value: metrics.metrics.roles_with_security_clearance,
      icon: FiTrendingUp,
      color: 'bg-red-50 text-red-600',
      borderColor: 'border-red-200',
    },
  ];

  return (
    <div>
      {/* Header */}
      <div className="flex items-center justify-between mb-6">
        <div>
          <h2 className="text-2xl font-bold text-gray-900">Job Market Metrics</h2>
          <p className="text-sm text-gray-600 mt-1">
            Last updated: {lastUpdated}
          </p>
        </div>
        <button
          onClick={loadMetrics}
          disabled={loading}
          className="p-2 rounded-lg bg-gray-100 hover:bg-gray-200 transition-colors disabled:opacity-50"
          title="Refresh metrics"
        >
          <FiRefreshCw className={`w-5 h-5 ${loading ? 'animate-spin' : ''}`} />
        </button>
      </div>

      {/* Total Jobs Overview */}
      <div className="bg-gradient-to-r from-blue-600 to-blue-700 rounded-lg p-6 mb-6 text-white">
        <h3 className="text-sm font-medium opacity-90 mb-2">Total Jobs Indexed</h3>
        <div className="flex items-end gap-4">
          <div className="text-4xl font-bold">{metrics.total_jobs}</div>
          <div className="mb-1">
            <p className="text-sm">
              {metrics.ingestion.new_jobs_today} added today
            </p>
          </div>
        </div>
      </div>

      {/* Metrics Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
        {metricCards.map((card) => {
          const Icon = card.icon;
          return (
            <div
              key={card.label}
              className={`rounded-lg border-2 ${card.borderColor} ${card.color} p-6`}
            >
              <div className="flex items-start justify-between mb-4">
                <div>
                  <p className="text-sm font-medium opacity-75">{card.label}</p>
                  <p className="text-3xl font-bold mt-1">{card.value}</p>
                </div>
                <Icon className="w-8 h-8 opacity-50" />
              </div>
              <p className="text-xs opacity-50">
                {((card.value / metrics.total_jobs) * 100).toFixed(1)}% of total
              </p>
            </div>
          );
        })}
      </div>

      {/* Ingestion Info */}
      <div className="mt-6 bg-gray-50 rounded-lg p-4 border border-gray-200">
        <h4 className="text-sm font-semibold text-gray-900 mb-3">
          Last Ingestion Details
        </h4>
        <div className="grid grid-cols-2 gap-4 text-sm">
          <div>
            <p className="text-gray-600">Sources</p>
            <p className="font-medium text-gray-900">
              {metrics.ingestion.sources.join(', ')}
            </p>
          </div>
          <div>
            <p className="text-gray-600">Processing Time</p>
            <p className="font-medium text-gray-900">
              {metrics.ingestion.execution_time_seconds}s
            </p>
          </div>
        </div>
      </div>
    </div>
  );
}
