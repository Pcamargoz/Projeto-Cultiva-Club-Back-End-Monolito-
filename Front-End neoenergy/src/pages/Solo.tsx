import { useState } from 'react';
import {
  Droplets,
  Thermometer,
  FlaskConical,
  Leaf,
  CheckCircle2,
  AlertTriangle,
} from 'lucide-react';
import { PageHeader } from '@/components/layout/PageHeader';
import { KPICard } from '@/components/domain/KPICard';
import { LineChartCard } from '@/components/charts/LineChartCard';
import { BarChartCard } from '@/components/charts/BarChartCard';
import { CHART_COLORS } from '@/components/charts/chartTheme';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/Card';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { cn } from '@/lib/cn';

type Period = 'dia' | 'semana' | 'mes' | 'ano';
type RecStatus = 'ideal' | 'warning' | 'critical';

/**
 * Dados visuais inline. Sem services, sem hooks de dados.
 */
const SOIL_DATA = {
  current: {
    humidityPct: 68,
    tempC: 24,
    ph: 6.4,
    nutrients: 'Alto',
  },
  humidity: {
    dia: [
      { label: '00h', humidity: 64 },
      { label: '03h', humidity: 65 },
      { label: '06h', humidity: 70 },
      { label: '09h', humidity: 72 },
      { label: '12h', humidity: 71 },
      { label: '15h', humidity: 69 },
      { label: '18h', humidity: 68 },
      { label: '21h', humidity: 67 },
    ],
    semana: [
      { label: 'Seg', humidity: 62 },
      { label: 'Ter', humidity: 64 },
      { label: 'Qua', humidity: 66 },
      { label: 'Qui', humidity: 69 },
      { label: 'Sex', humidity: 70 },
      { label: 'Sáb', humidity: 68 },
      { label: 'Dom', humidity: 68 },
    ],
    mes: [
      { label: 'Sem 1', humidity: 61 },
      { label: 'Sem 2', humidity: 64 },
      { label: 'Sem 3', humidity: 66 },
      { label: 'Sem 4', humidity: 68 },
    ],
    ano: [
      { label: 'Jan', humidity: 72 },
      { label: 'Fev', humidity: 70 },
      { label: 'Mar', humidity: 68 },
      { label: 'Abr', humidity: 64 },
      { label: 'Mai', humidity: 62 },
      { label: 'Jun', humidity: 58 },
      { label: 'Jul', humidity: 56 },
      { label: 'Ago', humidity: 60 },
      { label: 'Set', humidity: 63 },
      { label: 'Out', humidity: 66 },
      { label: 'Nov', humidity: 68 },
      { label: 'Dez', humidity: 70 },
    ],
  },
  history: [
    { day: 'Seg', humidity: 62 },
    { day: 'Ter', humidity: 64 },
    { day: 'Qua', humidity: 66 },
    { day: 'Qui', humidity: 69 },
    { day: 'Sex', humidity: 70 },
    { day: 'Sáb', humidity: 68 },
    { day: 'Dom', humidity: 68 },
  ],
  soilType: {
    name: 'Franco',
    position: 50,
    description: 'Ideal para hortas e jardins. Boa drenagem e retenção balanceada de nutrientes.',
  },
  recommendation: {
    status: 'ideal' as RecStatus,
    title: 'Solo em ótima condição!',
    text: 'Os níveis de umidade, pH e nutrientes estão dentro da faixa ideal para o tipo de cultivo atual. Mantenha a irrigação atual e continue monitorando.',
  },
};

const STATUS_META: Record<
  RecStatus,
  { variant: 'success' | 'warning' | 'danger'; icon: typeof CheckCircle2; label: string }
> = {
  ideal: { variant: 'success', icon: CheckCircle2, label: 'Ideal' },
  warning: { variant: 'warning', icon: AlertTriangle, label: 'Atenção' },
  critical: { variant: 'danger', icon: AlertTriangle, label: 'Crítico' },
};

export function Solo() {
  const [period, setPeriod] = useState<Period>('semana');
  const data = SOIL_DATA;

  const RecIcon = STATUS_META[data.recommendation.status].icon;
  const recVariant = STATUS_META[data.recommendation.status].variant;
  const recLabel = STATUS_META[data.recommendation.status].label;

  return (
    <>
      <PageHeader
        title="Solo do Jardim"
        subtitle="Monitore as condições do solo em tempo real"
      />

      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <KPICard
          icon={<Droplets size={16} />}
          label="Umidade"
          value={`${data.current.humidityPct}`}
          unit="%"
          variant="with-gauge"
          gaugeValue={data.current.humidityPct}
          gaugeStatus={data.current.humidityPct >= 60 ? 'ideal' : 'warning'}
          subtext="Ideal — faixa 60–75%"
        />
        <KPICard
          icon={<Thermometer size={16} />}
          label="Temperatura"
          value={`${data.current.tempC}`}
          unit="°C"
          subtext="Ideal — faixa 18–28°C"
        />
        <KPICard
          icon={<FlaskConical size={16} />}
          label="pH"
          value={data.current.ph.toFixed(1)}
          subtext="Ideal — levemente ácido"
        />
        <KPICard
          icon={<Leaf size={16} />}
          label="Nutrientes"
          value={data.current.nutrients}
          subtext="NPK Balanceado"
        />
      </div>

      <div className="mt-6 grid gap-4 lg:grid-cols-3">
        <LineChartCard
          className="lg:col-span-2"
          title="Umidade do Solo"
          subtitle="Histórico de umidade (%)"
          data={data.humidity[period]}
          period={period}
          onPeriodChange={setPeriod}
          height={280}
          showLegend={false}
          series={[{ key: 'humidity', label: 'Umidade', color: CHART_COLORS.accent }]}
        />

        <Card>
          <CardHeader>
            <CardTitle>Tipo de Solo</CardTitle>
            <Badge variant="accent" size="sm">
              {data.soilType.name}
            </Badge>
          </CardHeader>
          <CardContent className="space-y-3">
            <SoilTypeSlider position={data.soilType.position} name={data.soilType.name} />
            <p className="text-xs text-text-muted">{data.soilType.description}</p>
            <Button variant="secondary" size="sm" fullWidth>
              Ver recomendações
            </Button>
          </CardContent>
        </Card>
      </div>

      <div className="mt-6 grid gap-4 lg:grid-cols-3">
        <BarChartCard
          className="lg:col-span-2"
          title="Histórico de Umidade"
          subtitle="Últimos 7 dias (%)"
          data={data.history}
          dataKey="humidity"
          xKey="day"
          unit="%"
          height={220}
        />

        <Card>
          <CardHeader>
            <CardTitle>Recomendações</CardTitle>
            <Badge variant={recVariant} size="sm">
              <RecIcon size={11} /> {recLabel}
            </Badge>
          </CardHeader>
          <CardContent>
            <div className="text-md font-medium text-text-primary mb-1">
              {data.recommendation.title}
            </div>
            <p className="text-sm text-text-muted">{data.recommendation.text}</p>
          </CardContent>
        </Card>
      </div>
    </>
  );
}

function SoilTypeSlider({ position, name }: { position: number; name: string }) {
  const pos = Math.max(0, Math.min(100, position));
  return (
    <div>
      <div className="relative h-2 rounded-full bg-gradient-to-r from-warning/40 via-accent/60 to-info/40">
        <div
          className="absolute top-1/2 -translate-y-1/2 h-4 w-4 rounded-full bg-accent border-2 border-bg-surface shadow"
          style={{ left: `calc(${pos}% - 8px)` }}
          aria-hidden
        />
      </div>
      <div className="flex justify-between text-2xs text-text-muted mt-2 uppercase tracking-wide">
        <span className={cn(name === 'Arenoso' && 'text-text-primary font-semibold')}>Arenoso</span>
        <span className={cn(name === 'Franco' && 'text-text-primary font-semibold')}>Franco</span>
        <span className={cn(name === 'Argiloso' && 'text-text-primary font-semibold')}>
          Argiloso
        </span>
      </div>
    </div>
  );
}
