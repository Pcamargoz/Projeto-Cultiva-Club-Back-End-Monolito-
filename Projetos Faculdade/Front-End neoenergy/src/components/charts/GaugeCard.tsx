import { type ReactNode } from 'react';
import { PolarAngleAxis, RadialBar, RadialBarChart, ResponsiveContainer } from 'recharts';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/Card';
import { CHART_COLORS } from './chartTheme';
import { cn } from '@/lib/cn';

export type GaugeStatus = 'ideal' | 'warning' | 'critical';

export interface GaugeCardProps {
  title?: string;
  subtitle?: ReactNode;
  value: number;
  max?: number;
  label?: string;
  status?: GaugeStatus;
  unit?: string;
  size?: number;
  className?: string;
  /** Quando true, renderiza só o gauge (sem Card). Útil para incorporar dentro de KPICard. */
  bare?: boolean;
}

const STATUS_COLOR: Record<GaugeStatus, string> = {
  ideal: CHART_COLORS.accent,
  warning: CHART_COLORS.warning,
  critical: CHART_COLORS.danger,
};

function Gauge({
  value,
  max = 100,
  size = 160,
  unit = '%',
  status = 'ideal',
}: Pick<GaugeCardProps, 'value' | 'max' | 'size' | 'unit' | 'status'>) {
  const pct = Math.max(0, Math.min(100, (value / (max ?? 100)) * 100));
  const color = STATUS_COLOR[status ?? 'ideal'];
  const data = [{ name: 'v', value: pct, fill: color }];

  return (
    <div className="relative inline-flex" style={{ width: size, height: size }}>
      <ResponsiveContainer>
        <RadialBarChart
          innerRadius="72%"
          outerRadius="100%"
          data={data}
          startAngle={220}
          endAngle={-40}
        >
          <PolarAngleAxis type="number" domain={[0, 100]} tick={false} />
          <RadialBar
            dataKey="value"
            cornerRadius={12}
            background={{ fill: 'var(--bg-elevated)' }}
          />
        </RadialBarChart>
      </ResponsiveContainer>
      <div className="absolute inset-0 flex flex-col items-center justify-center pointer-events-none">
        <div
          className="font-semibold tracking-display text-text-primary"
          style={{ fontSize: Math.round(size * 0.22) }}
        >
          {value}
          <span className="text-text-muted text-base font-medium ml-0.5">{unit}</span>
        </div>
      </div>
    </div>
  );
}

export function GaugeCard({
  title,
  subtitle,
  value,
  max = 100,
  label,
  status = 'ideal',
  unit = '%',
  size = 180,
  className,
  bare = false,
}: GaugeCardProps) {
  const gauge = (
    <div className="flex flex-col items-center gap-2">
      <Gauge value={value} max={max} size={size} unit={unit} status={status} />
      {label ? <div className="text-xs text-text-muted">{label}</div> : null}
    </div>
  );

  if (bare) return <div className={className}>{gauge}</div>;

  return (
    <Card className={cn('flex flex-col', className)}>
      {title ? (
        <CardHeader>
          <div className="min-w-0">
            <CardTitle>{title}</CardTitle>
            {subtitle ? <div className="text-xs text-text-muted mt-1">{subtitle}</div> : null}
          </div>
        </CardHeader>
      ) : null}
      <CardContent className="flex items-center justify-center">{gauge}</CardContent>
    </Card>
  );
}

export { Gauge };
