import { forwardRef, type InputHTMLAttributes, type ReactNode } from 'react';
import { cn } from '@/lib/cn';

export interface InputProps extends InputHTMLAttributes<HTMLInputElement> {
  label?: string;
  hint?: string;
  error?: string;
  leftIcon?: ReactNode;
  rightSlot?: ReactNode;
}

export const Input = forwardRef<HTMLInputElement, InputProps>(
  ({ className, label, hint, error, leftIcon, rightSlot, id, ...props }, ref) => {
    const inputId = id ?? `input-${Math.random().toString(36).slice(2, 9)}`;
    return (
      <div className="flex flex-col gap-1.5">
        {label ? (
          <label htmlFor={inputId} className="text-xs font-medium text-text-muted">
            {label}
          </label>
        ) : null}
        <div
          className={cn(
            'flex items-center gap-2 h-11 px-3 rounded-lg bg-bg-elevated border border-border',
            'transition-colors duration-150',
            'focus-within:border-accent focus-within:bg-bg-surface',
            error && 'border-danger/60 focus-within:border-danger',
          )}
        >
          {leftIcon ? <span className="text-text-subtle shrink-0">{leftIcon}</span> : null}
          <input
            ref={ref}
            id={inputId}
            className={cn(
              'flex-1 bg-transparent outline-none text-sm text-text-primary',
              'placeholder:text-text-subtle',
              className,
            )}
            {...props}
          />
          {rightSlot ? <span className="shrink-0">{rightSlot}</span> : null}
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

Input.displayName = 'Input';
