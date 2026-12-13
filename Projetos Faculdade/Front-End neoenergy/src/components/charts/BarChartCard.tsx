import { type ReactNode } from 'react';
import {
  Bar,
  BarChart,
  CartesianGrid,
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

export interface BarChartCardProps {
  title: string;
  subtitle?: ReactNode;
  data: readonly object[];
  dataKey: string;
  xKey?: string;
  height?: number;
  unit?: string;
  period?: Period;
  onPeriodChange?: (p: Period) => void;
  color?: string;
  className?: string;
}

export function BarChartCard({
  title,
  subtitle,
  data,
  dataKey,
  xKey = 'day',
  height = 220,
  unit,
  period,
  onPeriodChange,
  color = CHART_COLORS.accent,
  className,
}: BarChartCardProps) {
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
            <BarChart data={data as Array<Record<string, number | string>>} margin={{ top: 8, right: 8, left: -16, bottom: 0 }}>
              <CartesianGrid stroke={CHART_COLORS.border} strokeDasharray="3 6" vertical={false} />
              <XAxis dataKey={xKey} {...AXIS_PROPS} />
              <YAxis
                {...AXIS_PROPS}
                width={36}
                tickFormatter={(v) => (unit ? `${v}${unit}` : String(v))}
              />
              <Tooltip
                {...TOOLTIP_STYLE}
                formatter={(value) => (unit ? `${value as number} ${unit}` : (value as number))}
              />
              <Bar dataKey={dataKey} fill={color} radius={[6, 6, 0, 0]} maxBarSize={40} />
            </BarChart>
          </ResponsiveContainer>
        </div>
      </CardContent>
    </Card>
  );
}
