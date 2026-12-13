import { type ReactNode } from 'react';
import { cn } from '@/lib/cn';

export interface TabItem {
  id: string;
  label: ReactNode;
  icon?: ReactNode;
  disabled?: boolean;
}

export interface TabsProps {
  items: TabItem[];
  value: string;
  onChange: (id: string) => void;
  className?: string;
  size?: 'sm' | 'md';
  variant?: 'underline' | 'pills';
}

export function Tabs({
  items,
  value,
  onChange,
  className,
  size = 'md',
  variant = 'underline',
}: TabsProps) {
  if (variant === 'pills') {
    return (
      <div
        role="tablist"
        className={cn(
          'inline-flex items-center gap-1 p-1 rounded-lg bg-bg-elevated border border-border',
          className,
        )}
      >
        {items.map((item) => {
          const active = item.id === value;
          return (
            <button
              key={item.id}
              role="tab"
              aria-selected={active}
              disabled={item.disabled}
              onClick={() => onChange(item.id)}
              className={cn(
                'inline-flex items-center gap-2 rounded-md font-medium transition-colors',
                size === 'sm' ? 'h-7 px-3 text-xs' : 'h-9 px-4 text-sm',
                active
                  ? 'bg-bg-surface text-text-primary shadow-inset-sm'
                  : 'text-text-muted hover:text-text-primary',
                item.disabled && 'opacity-40 cursor-not-allowed',
              )}
            >
              {item.icon}
              {item.label}
            </button>
          );
        })}
      </div>
    );
  }

  return (
    <div
      role="tablist"
      className={cn('flex items-center gap-1 border-b border-border', className)}
    >
      {items.map((item) => {
        const active = item.id === value;
        return (
          <button
            key={item.id}
            role="tab"
            aria-selected={active}
            disabled={item.disabled}
            onClick={() => onChange(item.id)}
            className={cn(
              'inline-flex items-center gap-2 px-4 -mb-px border-b-2 font-medium transition-colors',
              size === 'sm' ? 'h-9 text-xs' : 'h-11 text-sm',
              active
                ? 'border-accent text-text-primary'
                : 'border-transparent text-text-muted hover:text-text-primary',
              item.disabled && 'opacity-40 cursor-not-allowed',
            )}
          >
            {item.icon}
            {item.label}
          </button>
        );
      })}
    </div>
  );
}
