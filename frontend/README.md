# My Job Finder - React Frontend

## Overview

This is the React 18 + TypeScript + Tailwind CSS frontend for My Job Finder - an AI-powered cloud engineer job discovery platform.

## Features

- 🔍 **Smart Job Search** - Search and filter 1,500+ cloud engineer roles
- 🏠 **Relocation Focus** - Easily identify roles with relocation packages
- 💾 **Save Jobs** - Bookmark interesting opportunities
- 📊 **Analytics Dashboard** - View job market metrics in real-time
- ⚡ **Instant Search** - <500ms results via S3 JSON caching
- 📱 **Responsive Design** - Works on desktop and mobile

## Tech Stack

- **React 18** - Modern UI framework
- **TypeScript** - Type-safe JavaScript
- **Tailwind CSS** - Utility-first styling
- **Vite** - Fast build tool
- **React Icons** - Icon library
- **S3 JSON** - Client-side data sourcing

## Project Structure

```
frontend/
├── src/
│   ├── components/          # Reusable React components
│   │   ├── SearchBar.tsx     # Search input component
│   │   ├── FilterPanel.tsx   # Advanced filters
│   │   ├── JobCard.tsx       # Job listing card
│   │   └── Dashboard.tsx     # Metrics dashboard
│   ├── hooks/               # Custom React hooks
│   │   └── useJobSearch.ts  # Job search logic
│   ├── services/            # API/data services
│   │   └── s3Service.ts     # S3 data fetching
│   ├── types/               # TypeScript interfaces
│   │   └── index.ts         # All type definitions
│   ├── styles/              # Global styles
│   │   └── globals.css      # Tailwind + custom CSS
│   ├── App.tsx              # Main app component
│   ├── main.tsx             # Entry point
│   └── vite-env.d.ts        # Vite environment types
├── index.html               # HTML template
├── vite.config.ts           # Vite configuration
├── tailwind.config.js       # Tailwind configuration
├── tsconfig.json            # TypeScript configuration
├── package.json             # Dependencies
└── README.md                # This file
```

## Getting Started

### Prerequisites

- Node.js 18+
- npm or yarn

### Installation

```bash
cd frontend

# Install dependencies
npm install

# Create environment file
cp .env.example .env.local

# Edit environment variables
nano .env.local
```

### Development

```bash
# Start development server
npm run dev

# Open browser at http://localhost:5173
```

### Build

```bash
# Create production build
npm run build

# Preview production build
npm run preview
```

## Configuration

### Environment Variables (.env.local)

```env
# S3 Configuration
VITE_S3_JOBS_JSON_URL=https://bucket.s3.amazonaws.com/jobs.json
VITE_S3_METRICS_JSON_URL=https://bucket.s3.amazonaws.com/metrics.json

# API Configuration (for future backend)
VITE_API_URL=http://localhost:8000
VITE_API_BASE_PATH=/api

# Feature Flags
VITE_FEATURE_USER_AUTH=false
VITE_FEATURE_ANALYTICS=false
```

## Component Documentation

### SearchBar
Search input with clear button and focus states.

```tsx
<SearchBar
  value={searchTerm}
  onChange={updateSearch}
  onClear={clearSearch}
/>
```

### FilterPanel
Advanced filters for cloud platform, seniority, work type, salary, relocation, and security clearance.

```tsx
<FilterPanel
  filters={filters}
  onFilterChange={updateFilters}
  onClearFilters={clearFilters}
  totalJobs={totalJobs}
  filteredCount={filteredCount}
/>
```

### JobCard
Job listing with company info, badges, skills, salary, and apply button.

```tsx
<JobCard
  job={job}
  isSaved={isSaved}
  onSaveClick={handleSave}
/>
```

### Dashboard
Real-time metrics showing job market trends.

```tsx
<Dashboard />
```

## Hooks

### useJobSearch
Manages job search, filtering, and state.

```tsx
const {
  jobs,                // Filtered jobs
  totalJobs,           // Total available
  filteredCount,       // Current filter count
  loading,             // Loading state
  error,               // Error message
  filters,             // Current filters
  searchTerm,          // Search term
  updateFilters,       // Update filters
  updateSearch,        // Update search
  clearFilters,        // Clear all filters
  reloadJobs,          // Refresh jobs
} = useJobSearch();
```

## Services

### s3Service
Handles data fetching from S3 JSON caches.

```tsx
// Fetch all jobs
const jobs = await fetchJobsFromS3();

// Fetch metrics
const metrics = await fetchMetricsFromS3();

// Filter jobs locally
const filtered = filterJobs(jobs, searchTerm, filters);

// Save job to localStorage
saveJobLocally(jobId);

// Check if job is saved
const isSaved = isJobSaved(jobId);
```

## Data Flow

1. **Component mounts** → `useJobSearch` hook loads jobs from S3
2. **User searches** → `updateSearch()` updates search term
3. **User filters** → `updateFilters()` updates filter state
4. **Jobs filter** → `useEffect` triggers client-side filtering
5. **Results display** → `JobCard` components render filtered jobs
6. **User saves job** → `saveJobLocally()` persists to localStorage

## Styling

Uses Tailwind CSS utility classes with custom extensions:

- **Colors** - Blue for primary, green for relocation, purple for security
- **Spacing** - Consistent padding/margins using Tailwind scale
- **Typography** - Clear hierarchy with font weights
- **Responsive** - Mobile-first design with `md:` and `lg:` breakpoints

## State Management

Currently uses React hooks + localStorage for MVP:
- Search term state
- Filter state
- Saved jobs array
- Dashboard metrics

In V1, upgrade to:
- Zustand (state management)
- React Query (data fetching + caching)
- DynamoDB (persistent save jobs)

## Performance

- **Code Splitting** - Components lazy-loaded via Vite
- **CSS Optimization** - Tailwind purges unused styles
- **Caching** - S3 JSON cached by CloudFront
- **Client-side Filtering** - No API calls for search
- **Build Time** - <1s with Vite

## Browser Support

- Chrome (latest)
- Firefox (latest)
- Safari (latest)
- Edge (latest)

## Troubleshooting

### S3 CORS Error
Ensure S3 bucket has CORS headers:
```json
{
  "AllowedHeaders": ["*"],
  "AllowedMethods": ["GET"],
  "AllowedOrigins": ["https://yourdomain.com"],
  "ExposeHeaders": ["x-amz-meta-*"]
}
```

### Empty Results
Check that `VITE_S3_JOBS_JSON_URL` points to correct S3 bucket.

### Styling Not Applied
Ensure `globals.css` is imported in `main.tsx`:
```tsx
import './styles/globals.css'
```

## Next Steps (V1)

- [ ] User authentication (email/password, OAuth)
- [ ] Alert system integration
- [ ] Resume upload & parsing
- [ ] Saved jobs backend (DynamoDB)
- [ ] Map visualization
- [ ] Advanced analytics

## Contributing

See parent project README for guidelines.

## License

MIT - See parent project for details.

## Support

For issues or questions:
1. Check this README
2. Review project ARCHITECTURE.md
3. Check parent project documentation
4. Open GitHub issue

---

**Built with ❤️ using React 18 + TypeScript + Tailwind CSS**
