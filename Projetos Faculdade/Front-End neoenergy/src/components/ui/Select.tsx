import { forwardRef, type SelectHTMLAttributes } from 'react';
import { ChevronDown } from 'lucide-react';
import { cn } from '@/lib/cn';

export interface SelectOption {
  value: string;
  label: string;
}

export interface SelectProps extends SelectHTMLAttributes<HTMLSelectElement> {
  label?: string;
  options: SelectOption[];
  hint?: string;
  error?: string;
}

export const Select = forwardRef<HTMLSelectElement, SelectProps>(
  ({ className, label, options, hint, error, id, ...props }, ref) => {
    const selectId = id ?? `select-${Math.random().toString(36).slice(2, 9)}`;
    return (
      <div className="flex flex-col gap-1.5">
        {label ? (
          <label htmlFor={selectId} className="text-xs font-medium text-text-muted">
            {label}
          </label>
        ) : null}
        <div
          className={cn(
            'relative flex items-center h-11 rounded-lg bg-bg-elevated border border-border',
            'focus-within:border-accent focus-within:bg-bg-surface transition-colors',
            error && 'border-danger/60',
          )}
        >
          <select
            ref={ref}
            id={selectId}
            className={cn(
              'appearance-none w-full bg-transparent text-sm text-text-primary px-3 pr-9 h-full',
              'outline-none cursor-pointer',
              className,
            )}
            {...props}
          >
            {options.map((opt) => (
              <option key={opt.value} value={opt.value}>
                {opt.label}
              </option>
            ))}
          </select>
          <ChevronDown
            size={16}
            className="absolute right-3 text-text-subtle pointer-events-none"
          />
        </div>
        {error ? (
          <p className="text-xs text-danger">{error}</p>
        ) : hint ? (
          <p className="text-xs text-text-subtle">{hint}</p>
        ) : null}
      </div>
    );
  },
);

Select.displayName = 'Select';
