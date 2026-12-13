import { type ReactNode } from 'react';
import { cn } from '@/lib/cn';

export type EventIconColor = 'accent' | 'info' | 'warning' | 'danger' | 'success' | 'muted';

export interface EventTimelineItemProps {
  time: string;
  icon: ReactNode;
  iconColor?: EventIconColor;
  title: string;
  description?: string;
  /** Quando `true`, oculta a linha vertical (usar no último item da timeline). */
  last?: boolean;
}

const ICON_BG: Record<EventIconColor, string> = {
  accent: 'bg-accent-soft text-accent',
  info: 'bg-info/15 text-info',
  warning: 'bg-warning/15 text-warning',
  danger: 'bg-danger/15 text-danger',
  success: 'bg-success/15 text-success',
  muted: 'bg-bg-elevated text-text-muted',
};

export function EventTimelineItem({
  time,
  icon,
  iconColor = 'accent',
  title,
  description,
  last = false,
}: EventTimelineItemProps) {
  return (
    <div className="relative flex gap-4 pb-5 last:pb-0">
      {/* Trilho vertical */}
      {!last ? (
        <span
          aria-hidden
          className="absolute left-[19px] top-10 bottom-0 w-px bg-border"
        />
      ) : null}

      {/* Bolinha + ícone */}
      <div className="shrink-0">
        <div
          className={cn(
            'inline-flex h-10 w-10 items-center justify-center rounded-full',
            'ring-4 ring-bg-surface',
            ICON_BG[iconColor],
          )}
        >
          {icon}
        </div>
      </div>

      <div className="min-w-0 flex-1 pt-1">
        <div className="flex items-baseline gap-3 flex-wrap">
          <span className="text-xs font-mono text-text-muted">{time}</span>
          <h4 className="text-sm font-semibold text-text-primary">{title}</h4>
        </div>
        {description ? (
          <p className="mt-0.5 text-sm text-text-muted">{description}</p>
        ) : null}
      </div>
    </div>
  );
}
