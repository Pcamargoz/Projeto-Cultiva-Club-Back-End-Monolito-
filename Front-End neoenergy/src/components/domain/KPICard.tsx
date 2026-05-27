import { type ReactNode } from 'react';
import { Line, LineChart, ResponsiveContainer } from 'recharts';
import { ArrowDownRight, ArrowUpRight } from 'lucide-react';
import { Card } from '@/components/ui/Card';
import { Gauge } from '@/components/charts/GaugeCard';
import type { GaugeStatus } from '@/components/charts/GaugeCard';
import { CHART_COLORS } from '@/components/charts/chartTheme';
import { cn } from '@/lib/cn';

export type KPIVariant = 'simple' | 'with-sparkline' | 'with-gauge';

export interface KPITrend {
  value: number; // percentage
  direction: 'up' | 'down';
  /** True quando a direção "for cima" é negativa (ex: consumo). Inverte a cor. */
  inverse?: boolean;
}

export interface KPICardProps {
  icon: ReactNode;
  label: string;
  value: ReactNode;
  unit?: string;
  subtext?: ReactNode;
  trend?: KPITrend;
  variant?: KPIVariant;
  sparklineData?: number[];
  sparklineColor?: string;
  gaugeValue?: number;
  gaugeMax?: number;
  gaugeStatus?: GaugeStatus;
  gaugeUnit?: string;
  className?: string;
}

function Sparkline({
  data,
  color = CHART_COLORS.accent,
}: {
  data: number[];
  color?: string;
}) {
  const series = data.map((v, i) => ({ i, v }));
  return (
    <div className="h-12 w-full -mb-1">
      <ResponsiveContainer>
        <LineChart data={series} margin={{ top: 4, right: 0, left: 0, bottom: 0 }}>
          <Line
            type="monotone"
            dataKey="v"
            stroke={color}
            strokeWidth={2}
            dot={false}
            isAnimationActive={true}
          />
        </LineChart>
      </ResponsiveContainer>
    </div>
  );
}

export function KPICard({
  icon,
  label,
  value,
  unit,
  subtext,
  trend,
  variant = 'simple',
  sparklineData,
  sparklineColor,
  gaugeValue,
  gaugeMax = 100,
  gaugeStatus = 'ideal',
  gaugeUnit = '%',
  className,
}: KPICardProps) {
  const trendBadge = trend ? (
    <span
      className={cn(
        'inline-flex items-center gap-0.5 text-xs font-medium',
        (trend.direction === 'up') !== Boolean(trend.inverse)
          ? 'text-success'
          : 'text-danger',
      )}
    >
      {trend.direction === 'up' ? (
        <ArrowUpRight size={13} />
      ) : (
        <ArrowDownRight size={13} />
      )}
      {trend.value}%
    </span>
  ) : null;

  return (
    <Card
      className={cn(
        'p-5 flex flex-col gap-3 hover:border-border-strong transition-colors',
        className,
      )}
    >
      <div className="flex items-start justify-between gap-3">
        <div className="flex items-center gap-2 min-w-0">
          <span className="inline-flex h-8 w-8 items-center justify-center rounded-lg bg-accent-soft text-accent shrink-0">
            {icon}
          </span>
          <span className="text-xs font-medium text-text-muted truncate">{label}</span>
        </div>
        {trendBadge}
      </div>

      {variant === 'with-gauge' && typeof gaugeValue === 'number' ? (
        <div className="flex items-center justify-center py-1">
          <Gauge
            value={gaugeValue}
            max={gaugeMax}
            size={120}
            unit={gaugeUnit}
            status={gaugeStatus}
          />
        </div>
      ) : (
        <div className="flex items-baseline gap-1.5">
          <span className="text-2xl sm:text-xl font-semibold tracking-display text-text-primary leading-none">
            {value}
          </span>
          {unit ? <span className="text-sm text-text-muted">{unit}</span> : null}
        </div>
      )}

      {variant === 'with-sparkline' && sparklineData && sparklineData.length > 0 ? (
        <Sparkline data={sparklineData} color={sparklineColor} />
      ) : null}

      {subtext ? <div className="text-xs text-text-muted">{subtext}</div> : null}
    </Card>
  );
}
