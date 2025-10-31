import { useState } from 'react';
import { FiSearch, FiX } from 'react-icons/fi';

interface SearchBarProps {
  value: string;
  onChange: (value: string) => void;
  onClear: () => void;
  placeholder?: string;
}

export function SearchBar({
  value,
  onChange,
  onClear,
  placeholder = 'Search jobs by title, company, or skills...',
}: SearchBarProps) {
  const [isFocused, setIsFocused] = useState(false);

  return (
    <div className="w-full">
      <div
        className={`flex items-center gap-3 px-4 py-3 border-2 rounded-lg transition-colors ${
          isFocused
            ? 'border-blue-500 bg-blue-50'
            : 'border-gray-200 bg-white hover:border-gray-300'
        }`}
      >
        <FiSearch className="w-5 h-5 text-gray-400" />
        <input
          type="text"
          value={value}
          onChange={(e) => onChange(e.target.value)}
          onFocus={() => setIsFocused(true)}
          onBlur={() => setIsFocused(false)}
          placeholder={placeholder}
          className="flex-1 outline-none bg-transparent text-gray-700 placeholder-gray-400"
        />
        {value && (
          <button
            onClick={onClear}
            className="p-1 hover:bg-gray-100 rounded-md transition-colors"
            title="Clear search"
          >
            <FiX className="w-5 h-5 text-gray-400 hover:text-gray-600" />
          </button>
        )}
      </div>
    </div>
  );
}
