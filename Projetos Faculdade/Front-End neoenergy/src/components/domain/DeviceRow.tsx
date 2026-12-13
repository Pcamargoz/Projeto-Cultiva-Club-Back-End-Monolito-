import { type ReactNode } from 'react';
import { Battery, Signal } from 'lucide-react';
import { Badge } from '@/components/ui/Badge';
import { cn } from '@/lib/cn';

export type DeviceStatus = 'online' | 'offline' | 'alert';

export interface DeviceMetric {
  label: string;
  value: string | number;
  kind?: 'battery' | 'signal' | 'percent';
}

export interface DeviceRowProps {
  icon: ReactNode;
  name: string;
  model?: string;
  status: DeviceStatus;
  metric?: DeviceMetric;
  onClick?: () => void;
  className?: string;
}

const STATUS_VARIANT = {
  online: 'success',
  offline: 'neutral',
  alert: 'warning',
} as const;

const STATUS_LABEL = {
  online: 'Online',
  offline: 'Offline',
  alert: 'Alerta',
} as const;

function MetricIcon({ kind }: { kind?: DeviceMetric['kind'] }) {
  if (kind === 'battery') return <Battery size={14} className="text-text-muted" />;
  if (kind === 'signal') return <Signal size={14} className="text-text-muted" />;
  return null;
}

export function DeviceRow({
  icon,
  name,
  model,
  status,
  metric,
  onClick,
  className,
}: DeviceRowProps) {
  const interactive = Boolean(onClick);
  return (
    <button
      type="button"
      onClick={onClick}
      disabled={!interactive}
      className={cn(
        'w-full flex items-center gap-3 p-3 rounded-lg transition-colors text-left',
        'border border-transparent',
        interactive
          ? 'hover:bg-bg-elevated hover:border-border cursor-pointer'
          : 'cursor-default',
        className,
      )}
    >
      <span className="inline-flex h-9 w-9 items-center justify-center rounded-lg bg-accent-soft text-accent shrink-0">
        {icon}
      </span>

      <div className="min-w-0 flex-1">
        <div className="text-sm font-medium text-text-primary truncate">{name}</div>
        {model ? (
          <div className="text-xs text-text-muted truncate">{model}</div>
        ) : null}
      </div>

      {metric ? (
        <div className="hidden sm:flex items-center gap-1.5 text-xs text-text-muted shrink-0">
          <MetricIcon kind={metric.kind} />
          <span className="font-medium text-text-primary">
            {metric.value}
            {metric.kind === 'percent' || metric.kind === 'battery' || metric.kind === 'signal'
              ? '%'
              : ''}
          </span>
          <span className="hidden md:inline">{metric.label}</span>
        </div>
      ) : null}

      <Badge variant={STATUS_VARIANT[status]} size="sm" dot>
        {STATUS_LABEL[status]}
      </Badge>
    </button>
  );
}
