import { cn } from '@/lib/cn';

export interface LogoProps {
  className?: string;
  mark?: boolean;
  size?: number;
}

export function Logo({ className, mark = false, size = 22 }: LogoProps) {
  return (
    <span className={cn('inline-flex items-center gap-2', className)}>
      <svg
        width={size}
        height={size}
        viewBox="0 0 32 32"
        fill="none"
        xmlns="http://www.w3.org/2000/svg"
        aria-hidden
      >
        <rect
          x="1.5"
          y="1.5"
          width="29"
          height="29"
          rx="8"
          fill="var(--bg-elevated)"
          stroke="var(--border-strong)"
        />
        <path
          d="M9 22c0-7 5-12 12-12-1 7-5 12-12 12z"
          fill="var(--accent)"
        />
        <circle cx="11" cy="20" r="1.4" fill="var(--accent)" />
        <path
          d="M9 22 14 17"
          stroke="var(--bg-primary)"
          strokeWidth="1.2"
          strokeLinecap="round"
        />
      </svg>
      {!mark ? (
        <span className="font-semibold text-text-primary tracking-tight">
          Neo<span className="text-accent">Energy</span>
        </span>
      ) : null}
    </span>
  );
}
