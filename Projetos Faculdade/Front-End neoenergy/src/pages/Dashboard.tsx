import { SunMedium, Zap, Droplets, Sprout, TrendingUp } from 'lucide-react';
import { PageHeader } from '@/components/layout/PageHeader';
import { KPICard } from '@/components/domain/KPICard';
import { LineChartCard } from '@/components/charts/LineChartCard';
import { CHART_COLORS } from '@/components/charts/chartTheme';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/Card';
import { Badge } from '@/components/ui/Badge';
import { cn } from '@/lib/cn';

/**
 * Dados visuais inline (mock visual).
 *
 * IMPORTANTE: Sem `useAsync`, sem `services`, sem JSON externo.
 * Quando o backend estiver pronto, basta substituir esta constante
 * por `useEffect` + `fetch()` — a estrutura da página continua igual.
 */
const DASHBOARD_DATA = {
  solar: {
    generatingKw: 7.48,
    todayKwh: 32.5,
    autonomyPct: 85,
    sparkline: [2.1, 3.4, 4.8, 5.6, 6.9, 7.4, 7.48, 7.2, 6.5, 5.1, 3.2, 1.4],
  },
  consumption: {
    currentKw: 12.6,
    todayKwh: 26.4,
    efficiencyPct: 60,
    sparkline: [3.2, 4.8, 5.5, 7.1, 8.6, 9.2, 10.8, 12.6, 12.1, 11.2, 9.4, 7.5],
  },
  soil: { status: 'Molhado', humidityPct: 68, tempC: 24 },
  irrigation: { status: 'Pronto para ativar', nextLabel: 'Amanhã, 06:00' },
  weekSummary: [
    { day: 'Seg', generation: 28.4, consumption: 24.1, economy: 12.3 },
    { day: 'Ter', generation: 31.2, consumption: 25.8, economy: 14.6 },
    { day: 'Qua', generation: 29.8, consumption: 22.4, economy: 16.1 },
    { day: 'Qui', generation: 33.5, consumption: 26.7, economy: 17.8 },
    { day: 'Sex', generation: 30.1, consumption: 28.2, economy: 11.4 },
    { day: 'Sáb', generation: 32.9, consumption: 24.5, economy: 18.2 },
    { day: 'Dom', generation: 32.5, consumption: 26.4, economy: 15.6 },
  ],
  devices: [
    { id: 'd1', name: 'Inversor Solar', status: 'online' as const, detail: 'Gerando 7.48 kW' },
    { id: 'd2', name: 'Sensor de Solo', status: 'online' as const, detail: 'Umidade 68%' },
    { id: 'd3', name: 'Controlador de Irrigação', status: 'online' as const, detail: 'Aguardando ciclo' },
    { id: 'd4', name: 'Bateria Residencial', status: 'online' as const, detail: '82% carga' },
  ],
  economy: { valueBRL: 78.6, changePct: 12 },
};

const STATUS_VARIANT = {
  online: 'success',
  offline: 'neutral',
  alert: 'warning',
} as const;

const STATUS_LABEL = {
  online: 'Online',
  offline: 'Offline',
  alert: 'Atenção',
} as const;

export function Dashboard() {
  const data = DASHBOARD_DATA;

  return (
    <>
      <PageHeader title="Visão Geral" subtitle="Resumo inteligente da sua casa" />

      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <KPICard
          icon={<SunMedium size={16} />}
          label="Energia Solar"
          value={data.solar.generatingKw.toFixed(2)}
          unit="kW"
          variant="with-sparkline"
          sparklineData={data.solar.sparkline}
          sparklineColor={CHART_COLORS.accent}
          subtext={`Hoje: ${data.solar.todayKwh} kWh · ${data.solar.autonomyPct}% Autonomia`}
        />
        <KPICard
          icon={<Zap size={16} />}
          label="Consumo da Casa"
          value={data.consumption.currentKw.toFixed(1)}
          unit="kW"
          variant="with-sparkline"
          sparklineData={data.consumption.sparkline}
          sparklineColor={CHART_COLORS.info}
          subtext={`Hoje: ${data.consumption.todayKwh} kWh · ${data.consumption.efficiencyPct}% Eficiência`}
        />
        <KPICard
          icon={<Sprout size={16} />}
          label="Solo do Jardim"
          value={data.soil.status}
          subtext={`Ideal · Umidade ${data.soil.humidityPct}% · ${data.soil.tempC}°C`}
        />
        <KPICard
          icon={<Droplets size={16} />}
          label="Irrigação"
          value={data.irrigation.status}
          subtext={`Próxima: ${data.irrigation.nextLabel}`}
        />
      </div>

      <div className="mt-6 grid gap-4 lg:grid-cols-3">
        <LineChartCard
          className="lg:col-span-2"
          title="Resumo Semanal"
          subtitle="Geração x Consumo x Economia nos últimos 7 dias"
          data={data.weekSummary}
          xKey="day"
          height={260}
          series={[
            { key: 'generation', label: 'Geração (kWh)', color: CHART_COLORS.accent },
            { key: 'consumption', label: 'Consumo (kWh)', color: CHART_COLORS.info },
            { key: 'economy', label: 'Economia (R$)', color: CHART_COLORS.warning },
          ]}
        />

        <Card>
          <CardHeader>
            <CardTitle>Dispositivos</CardTitle>
            <Badge variant="accent" size="sm">
              {data.devices.length}
            </Badge>
          </CardHeader>
          <CardContent className="space-y-3">
            {data.devices.map((d) => (
              <div
                key={d.id}
                className="flex items-center justify-between gap-3 p-3 rounded-lg bg-bg-elevated border border-border"
              >
                <div className="min-w-0">
                  <div className="text-sm font-medium text-text-primary truncate">{d.name}</div>
                  <div className="text-xs text-text-muted truncate">{d.detail}</div>
                </div>
                <Badge variant={STATUS_VARIANT[d.status]} size="sm" dot>
                  {STATUS_LABEL[d.status]}
                </Badge>
              </div>
            ))}
          </CardContent>
        </Card>
      </div>

      <div className="mt-6 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
        <Card className="lg:col-span-2">
          <CardHeader>
            <CardTitle>Economia estimada</CardTitle>
            <Badge variant="success" size="sm">
              <TrendingUp size={11} /> {data.economy.changePct}% vs semana passada
            </Badge>
          </CardHeader>
          <CardContent>
            <div className="flex items-baseline gap-2">
              <span className="text-3xl font-semibold tracking-display text-accent">
                R$ {data.economy.valueBRL.toFixed(2)}
              </span>
              <span className="text-sm text-text-muted">esta semana</span>
            </div>
            <p className="text-xs text-text-muted mt-2">
              Calculado com base na geração solar, eficiência do consumo e economia de água da
              irrigação inteligente.
            </p>
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <CardTitle>Próximas ações</CardTitle>
          </CardHeader>
          <CardContent className="space-y-3 text-xs text-text-muted">
            <ActionRow label="Irrigação da horta" detail={data.irrigation.nextLabel} />
            <ActionRow label="Limpeza dos painéis" detail="Em 8 dias" />
            <ActionRow label="Análise do solo" detail="Mensal — dia 30" />
          </CardContent>
        </Card>
      </div>
    </>
  );
}

function ActionRow({ label, detail }: { label: string; detail: string }) {
  return (
    <div className={cn('flex items-center justify-between gap-3 py-1.5')}>
      <span className="text-sm text-text-primary">{label}</span>
      <span className="text-text-muted">{detail}</span>
    </div>
  );
}
