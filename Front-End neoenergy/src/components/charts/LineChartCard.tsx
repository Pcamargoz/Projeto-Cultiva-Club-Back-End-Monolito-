import { type ReactNode } from 'react';
import {
  Area,
  AreaChart,
  CartesianGrid,
  Legend,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/Card';
import { PeriodTabs } from './PeriodTabs';
import { AXIS_PROPS, CHART_COLORS, TOOLTIP_STYLE } from './chartTheme';
import type { Period } from '@/types';
import { cn } from '@/lib/cn';

export interface LineSeries {
  key: string;
  label: string;
  color?: string;
}

export interface LineChartCardProps {
  title: string;
  subtitle?: ReactNode;
  data: readonly object[];
  series: LineSeries[];
  xKey?: string;
  height?: number;
  period?: Period;
  onPeriodChange?: (p: Period) => void;
  className?: string;
  showLegend?: boolean;
}

export function LineChartCard({
  title,
  subtitle,
  data,
  series,
  xKey = 'label',
  height = 240,
  period,
  onPeriodChange,
  className,
  showLegend = true,
}: LineChartCardProps) {
  return (
    <Card className={cn('flex flex-col', className)}>
      <CardHeader>
        <div className="min-w-0">
          <CardTitle>{title}</CardTitle>
          {subtitle ? <div className="text-xs text-text-muted mt-1">{subtitle}</div> : null}
        </div>
        {period && onPeriodChange ? (
          <PeriodTabs value={period} onChange={onPeriodChange} />
        ) : null}
      </CardHeader>
      <CardContent>
        <div style={{ width: '100%', height }}>
          <ResponsiveContainer>
            <AreaChart data={data as Array<Record<string, number | string>>} margin={{ top: 8, right: 8, left: -16, bottom: 0 }}>
              <defs>
                {series.map((s, i) => {
                  const color = s.color ?? (i === 0 ? CHART_COLORS.accent : CHART_COLORS.info);
                  return (
                    <linearGradient id={`grad-${s.key}`} key={s.key} x1="0" y1="0" x2="0" y2="1">
                      <stop offset="0%" stopColor={color} stopOpacity={0.35} />
                      <stop offset="100%" stopColor={color} stopOpacity={0} />
                    </linearGradient>
                  );
                })}
              </defs>
              <CartesianGrid stroke={CHART_COLORS.border} strokeDasharray="3 6" vertical={false} />
              <XAxis dataKey={xKey} {...AXIS_PROPS} />
              <YAxis {...AXIS_PROPS} width={36} />
              <Tooltip {...TOOLTIP_STYLE} />
              {showLegend && series.length > 1 ? (
                <Legend
                  iconType="circle"
                  wrapperStyle={{ fontSize: 11, color: 'var(--text-muted)' }}
                />
              ) : null}
              {series.map((s, i) => {
                const color = s.color ?? (i === 0 ? CHART_COLORS.accent : CHART_COLORS.info);
                return (
                  <Area
                    key={s.key}
                    type="monotone"
                    dataKey={s.key}
                    name={s.label}
                    stroke={color}
                    strokeWidth={2}
                    fill={`url(#grad-${s.key})`}
                    activeDot={{ r: 4, stroke: color, strokeWidth: 2, fill: 'var(--bg-surface)' }}
                  />
                );
              })}
            </AreaChart>
          </ResponsiveContainer>
        </div>
      </CardContent>
    </Card>
  );
}
