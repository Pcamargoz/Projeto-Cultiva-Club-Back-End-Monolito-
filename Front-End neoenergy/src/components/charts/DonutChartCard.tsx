import { Cell, Pie, PieChart, ResponsiveContainer, Tooltip } from 'recharts';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/Card';
import { CHART_COLORS, TOOLTIP_STYLE } from './chartTheme';
import { cn } from '@/lib/cn';

export interface DonutSlice {
  key: string;
  label: string;
  value: number;
  color?: string;
}

export interface DonutChartCardProps {
  title: string;
  subtitle?: string;
  data: DonutSlice[];
  /** Texto grande exibido no centro do donut. Se omitido, mostra a % do primeiro slice. */
  centerLabel?: string;
  centerSubtext?: string;
  height?: number;
  className?: string;
}

const DEFAULT_PALETTE = [
  CHART_COLORS.accent,
  CHART_COLORS.info,
  CHART_COLORS.warning,
  CHART_COLORS.success,
  CHART_COLORS.danger,
];

export function DonutChartCard({
  title,
  subtitle,
  data,
  centerLabel,
  centerSubtext,
  height = 220,
  className,
}: DonutChartCardProps) {
  const total = data.reduce((acc, s) => acc + s.value, 0);
  const primaryPct = total > 0 ? Math.round((data[0]?.value ?? 0) * 100) / Math.max(total, 1) : 0;
  const center = centerLabel ?? `${Math.round(primaryPct * 100) / 100}%`;

  return (
    <Card className={cn('flex flex-col', className)}>
      <CardHeader>
        <div className="min-w-0">
          <CardTitle>{title}</CardTitle>
          {subtitle ? <div className="text-xs text-text-muted mt-1">{subtitle}</div> : null}
        </div>
      </CardHeader>
      <CardContent>
        <div className="relative" style={{ width: '100%', height }}>
          <ResponsiveContainer>
            <PieChart>
              <Pie
                data={data}
                dataKey="value"
                nameKey="label"
                innerRadius="62%"
                outerRadius="92%"
                paddingAngle={2}
                stroke="var(--bg-surface)"
                strokeWidth={2}
              >
                {data.map((slice, i) => (
                  <Cell
                    key={slice.key}
                    fill={slice.color ?? DEFAULT_PALETTE[i % DEFAULT_PALETTE.length]}
                  />
                ))}
              </Pie>
              <Tooltip
                {...TOOLTIP_STYLE}
                formatter={(value) => `${value as number}%`}
              />
            </PieChart>
          </ResponsiveContainer>
          <div className="absolute inset-0 flex flex-col items-center justify-center pointer-events-none">
            <div className="text-2xl font-semibold tracking-display text-text-primary">{center}</div>
            {centerSubtext ? (
              <div className="text-xs text-text-muted">{centerSubtext}</div>
            ) : null}
          </div>
        </div>
        <ul className="mt-4 space-y-2">
          {data.map((slice, i) => {
            const color = slice.color ?? DEFAULT_PALETTE[i % DEFAULT_PALETTE.length];
            const pct = total > 0 ? Math.round((slice.value / total) * 100) : 0;
            return (
              <li key={slice.key} className="flex items-center justify-between text-xs">
                <span className="inline-flex items-center gap-2 text-text-muted">
                  <span
                    className="inline-block h-2.5 w-2.5 rounded-full"
                    style={{ background: color }}
                    aria-hidden
                  />
                  {slice.label}
                </span>
                <span className="font-medium text-text-primary">{pct}%</span>
              </li>
            );
          })}
        </ul>
      </CardContent>
    </Card>
  );
}
