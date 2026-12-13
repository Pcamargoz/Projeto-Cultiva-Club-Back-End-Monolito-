import { forwardRef, type HTMLAttributes } from 'react';
import { cva, type VariantProps } from 'class-variance-authority';
import { cn } from '@/lib/cn';

const avatarVariants = cva(
  'inline-flex items-center justify-center rounded-full bg-accent-soft text-accent font-semibold ' +
    'border border-border shrink-0 select-none overflow-hidden',
  {
    variants: {
      size: {
        sm: 'h-7 w-7 text-2xs',
        md: 'h-9 w-9 text-xs',
        lg: 'h-12 w-12 text-base',
      },
    },
    defaultVariants: { size: 'md' },
  },
);

export interface AvatarProps
  extends HTMLAttributes<HTMLSpanElement>,
    VariantProps<typeof avatarVariants> {
  src?: string;
  alt?: string;
  fallback?: string;
}

function initials(value?: string): string {
  if (!value) return '?';
  const parts = value.trim().split(/\s+/);
  if (parts.length === 1) return parts[0].slice(0, 2).toUpperCase();
  return ((parts[0]?.[0] ?? '') + (parts[parts.length - 1]?.[0] ?? '')).toUpperCase();
}

export const Avatar = forwardRef<HTMLSpanElement, AvatarProps>(
  ({ className, size, src, alt, fallback, ...props }, ref) => (
    <span ref={ref} className={cn(avatarVariants({ size }), className)} {...props}>
      {src ? (
        <img src={src} alt={alt ?? ''} className="h-full w-full object-cover" />
      ) : (
        <span>{initials(fallback ?? alt)}</span>
      )}
    </span>
  ),
);

Avatar.displayName = 'Avatar';
