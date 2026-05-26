import { forwardRef, type HTMLAttributes } from 'react';
import { cn } from '@/lib/cn';

export const Skeleton = forwardRef<HTMLDivElement, HTMLAttributes<HTMLDivElement>>(
  ({ className, ...props }, ref) => (
    <div
      ref={ref}
      aria-hidden
      className={cn(
        'animate-pulse rounded-md bg-bg-elevated/70',
        className,
      )}
      {...props}
    />
  ),
);

Skeleton.displayName = 'Skeleton';
