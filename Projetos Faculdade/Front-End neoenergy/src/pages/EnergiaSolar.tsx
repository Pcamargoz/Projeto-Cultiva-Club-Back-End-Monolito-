import { useState } from 'react';
import { Activity, SunMedium, CalendarDays, BatteryCharging, TrendingUp } from 'lucide-react';
import { PageHeader } from '@/components/layout/PageHeader';
import { KPICard } from '@/components/domain/KPICard';
import { LineChartCard } from '@/components/charts/LineChartCard';
import { BarChartCard } from '@/components/charts/BarChartCard';
import { DonutChartCard } from '@/components/charts/DonutChartCard';
import { CHART_COLORS } from '@/components/charts/chartTheme';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/Card';
import { Badge } from '@/components/ui/Badge';

type Period = 'dia' | 'semana' | 'mes' | 'ano';

/**
 * Dados visuais inline. Sem services, sem hooks de dados, sem mock JSON.
 * Quando o backend chegar, troque por `useEffect` + `fetch()`.
 */
const SOLAR_DATA = {
  kpis: {
    generatingNowKw: 7.48,
    todayKwh: 32.5,
    monthKwh: 236.7,
    autonomyPct: 85,
  },
  generation: {
    dia: [
      { label: '00h', geracao: 0, consumo: 1.8 },
      { label: '02h', geracao: 0, consumo: 1.4 },
      { label: '04h', geracao: 0, consumo: 1.2 },
      { label: '06h', geracao: 0.6, consumo: 2.1 },
      { label: '08h', geracao: 3.2, consumo: 3.4 },
      { label: '10h', geracao: 5.8, consumo: 4.6 },
      { label: '12h', geracao: 7.4, consumo: 5.2 },
      { label: '14h', geracao: 7.48, consumo: 6.8 },
      { label: '16h', geracao: 6.1, consumo: 7.2 },
      { label: '18h', geracao: 2.4, consumo: 8.4 },
      { label: '20h', geracao: 0.2, consumo: 6.1 },
      { label: '22h', geracao: 0, consumo: 3.2 },
    ],
    semana: [
      { label: 'Seg', geracao: 28.4, consumo: 24.1 },
      { label: 'Ter', geracao: 31.2, consumo: 25.8 },
      { label: 'Qua', geracao: 29.8, consumo: 22.4 },
      { label: 'Qui', geracao: 33.5, consumo: 26.7 },
      { label: 'Sex', geracao: 30.1, consumo: 28.2 },
      { label: 'Sáb', geracao: 32.9, consumo: 24.5 },
      { label: 'Dom', geracao: 32.5, consumo: 26.4 },
    ],
    mes: [
      { label: 'Sem 1', geracao: 218.6, consumo: 184.2 },
      { label: 'Sem 2', geracao: 226.4, consumo: 191.8 },
      { label: 'Sem 3', geracao: 234.1, consumo: 187.5 },
      { label: 'Sem 4', geracao: 236.7, consumo: 196.4 },
    ],
    ano: [
      { label: 'Jan', geracao: 942, consumo: 812 },
      { label: 'Fev', geracao: 884, consumo: 768 },
      { label: 'Mar', geracao: 956, consumo: 821 },
      { label: 'Abr', geracao: 912, consumo: 798 },
      { label: 'Mai', geracao: 936, consumo: 802 },
      { label: 'Jun', geracao: 862, consumo: 776 },
      { label: 'Jul', geracao: 894, consumo: 784 },
      { label: 'Ago', geracao: 928, consumo: 798 },
      { label: 'Set', geracao: 948, consumo: 812 },
      { label: 'Out', geracao: 962, consumo: 824 },
      { label: 'Nov', geracao: 944, consumo: 818 },
      { label: 'Dez', geracao: 922, consumo: 806 },
    ],
  },
  distribution: { selfConsumptionPct: 78, exportedPct: 22 },
  history: [
    { day: 'D-13', kwh: 27.8 },
    { day: 'D-12', kwh: 29.6 },
    { day: 'D-11', kwh: 30.1 },
    { day: 'D-10', kwh: 28.7 },
    { day: 'D-9', kwh: 31.9 },
    { day: 'D-8', kwh: 33.4 },
    { day: 'D-7', kwh: 28.4 },
    { day: 'D-6', kwh: 31.2 },
    { day: 'D-5', kwh: 29.8 },
    { day: 'D-4', kwh: 33.5 },
    { day: 'D-3', kwh: 30.1 },
    { day: 'D-2', kwh: 32.9 },
    { day: 'D-1', kwh: 32.5 },
    { day: 'Hoje', kwh: 32.5 },
  ],
  economy: { valueBRL: 78.6, changePct: 12 },
};

export function EnergiaSolar() {
  const [period, setPeriod] = useState<Period>('dia');
  const data = SOLAR_DATA;

  return (
    <>
      <PageHeader
        title="Energia Solar"
        subtitle="Acompanhe sua geração de energia em tempo real"
      />

      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <KPICard
          icon={<Activity size={16} />}
          label="Gerando agora"
          value={data.kpis.generatingNowKw.toFixed(2)}
          unit="kW"
          subtext="Pico do dia: 7.62 kW"
        />
        <KPICard
          icon={<SunMedium size={16} />}
          label="Energia hoje"
          value={data.kpis.todayKwh.toFixed(1)}
          unit="kWh"
          trend={{ value: 8, direction: 'up' }}
          subtext="vs. ontem"
        />
        <KPICard
          icon={<CalendarDays size={16} />}
          label="Este mês"
          value={data.kpis.monthKwh.toFixed(1)}
          unit="kWh"
          trend={{ value: 12, direction: 'up' }}
          subtext="vs. mês anterior"
        />
        <KPICard
          icon={<BatteryCharging size={16} />}
          label="Autonomia"
          value={`${data.kpis.autonomyPct}`}
          unit="%"
          subtext="do consumo total coberto"
        />
      </div>

      <div className="mt-6 grid gap-4 lg:grid-cols-3">
        <LineChartCard
          className="lg:col-span-2"
          title="Geração de Energia"
          subtitle="Comparação com o consumo (kWh)"
          data={data.generation[period]}
          period={period}
          onPeriodChange={setPeriod}
          height={300}
          series={[
            { key: 'geracao', label: 'Geração', color: CHART_COLORS.accent },
            { key: 'consumo', label: 'Consumo', color: CHART_COLORS.info },
          ]}
        />

        <DonutChartCard
          title="Distribuição"
          subtitle="Autoconsumo x Exportada"
          centerLabel={`${data.distribution.selfConsumptionPct}%`}
          centerSubtext="autoconsumo"
          data={[
            {
              key: 'self',
              label: 'Autoconsumo',
              value: data.distribution.selfConsumptionPct,
              color: CHART_COLORS.accent,
            },
            {
              key: 'export',
              label: 'Exportada',
              value: data.distribution.exportedPct,
              color: CHART_COLORS.info,
            },
          ]}
        />
      </div>

      <div className="mt-6 grid gap-4 lg:grid-cols-3">
        <BarChartCard
          className="lg:col-span-2"
          title="Histórico Diário"
          subtitle="Geração nos últimos 14 dias (kWh)"
          data={data.history}
          dataKey="kwh"
          xKey="day"
          unit=""
          height={240}
        />

        <Card>
          <CardHeader>
            <CardTitle>Economia</CardTitle>
            <Badge variant="success" size="sm">
              <TrendingUp size={11} /> {data.economy.changePct}%
            </Badge>
          </CardHeader>
          <CardContent className="space-y-2">
            <div className="text-3xl font-semibold tracking-display text-accent">
              R$ {data.economy.valueBRL.toFixed(2)}
            </div>
            <div className="text-xs text-text-muted">
              esta semana vs. semana passada.
            </div>
            <ul className="mt-3 space-y-1.5 text-xs text-text-muted">
              <li className="flex items-center justify-between">
                <span>Geração mensal</span>
                <span className="text-text-primary font-medium">
                  {data.kpis.monthKwh.toFixed(1)} kWh
                </span>
              </li>
              <li className="flex items-center justify-between">
                <span>Autonomia</span>
                <span className="text-text-primary font-medium">{data.kpis.autonomyPct}%</span>
              </li>
              <li className="flex items-center justify-between">
                <span>Exportação</span>
                <span className="text-text-primary font-medium">
                  {data.distribution.exportedPct}%
                </span>
              </li>
            </ul>
          </CardContent>
        </Card>
      </div>
    </>
  );
}
