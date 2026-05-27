import { useState } from 'react';
import { Clock, Droplets, Gauge as GaugeIcon, TrendingUp, Play } from 'lucide-react';
import { PageHeader } from '@/components/layout/PageHeader';
import { BarChartCard } from '@/components/charts/BarChartCard';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/Card';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Switch } from '@/components/ui/Switch';

interface Zone {
  id: string;
  name: string;
  time: string;
  days: string;
  active: boolean;
}

/**
 * Dados visuais inline. Sem services, sem hooks de dados.
 */
const IRRIGATION_DATA = {
  next: { label: 'Amanhã, 06:00', durationMin: 20 },
  system: { valvesActive: '2/4', pressureBar: 4.2, consumptionToday: 120 },
  zones: [
    { id: 'z1', name: 'Rega 1', time: '06:00', days: 'Seg, Qua, Sex', active: true },
    { id: 'z2', name: 'Rega 2', time: '19:00', days: 'Ter, Qui, Sáb', active: true },
    { id: 'z3', name: 'Rega 3', time: 'Dom', days: 'Opcional', active: false },
  ] as Zone[],
  history: [
    { day: 'Seg', liters: 42 },
    { day: 'Ter', liters: 36 },
    { day: 'Qua', liters: 48 },
    { day: 'Qui', liters: 40 },
    { day: 'Sex', liters: 38 },
  ],
  saving: { litersSaved: 280, changePct: 15 },
};

export function Irrigacao() {
  const [zones, setZones] = useState<Zone[]>(IRRIGATION_DATA.zones);

  function handleToggle(id: string) {
    setZones((prev) => prev.map((z) => (z.id === id ? { ...z, active: !z.active } : z)));
  }

  const data = IRRIGATION_DATA;

  return (
    <>
      <PageHeader
        title="Irrigação"
        subtitle="Gerencie a irrigação do seu jardim inteligente"
        actions={
          <Button leftIcon={<Play size={14} />} size="sm">
            Rega agora
          </Button>
        }
      />

      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
        <Card>
          <CardHeader>
            <CardTitle>Próxima Rega</CardTitle>
            <Badge variant="accent" size="sm">
              <Clock size={11} /> {data.next.durationMin} min
            </Badge>
          </CardHeader>
          <CardContent className="space-y-3">
            <div className="text-2xl font-semibold tracking-display text-text-primary">
              {data.next.label}
            </div>
            <div className="text-sm text-text-muted">
              Duração estimada de {data.next.durationMin} minutos. O sistema decide a vazão
              automaticamente.
            </div>
            <Button variant="secondary" size="sm" fullWidth>
              Rega manual
            </Button>
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <CardTitle>Status do Sistema</CardTitle>
            <Badge variant="success" size="sm" dot>
              Online
            </Badge>
          </CardHeader>
          <CardContent className="space-y-3">
            <StatusRow
              icon={<GaugeIcon size={14} />}
              label="Válvulas"
              value={`${data.system.valvesActive} ativadas`}
            />
            <StatusRow
              icon={<Droplets size={14} />}
              label="Pressão da Água"
              value={`${data.system.pressureBar.toFixed(1)} bar`}
            />
            <StatusRow
              icon={<TrendingUp size={14} />}
              label="Consumo"
              value={`${data.system.consumptionToday} L hoje`}
            />
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <CardTitle>Programação</CardTitle>
            <Badge variant="accent" size="sm">
              {zones.filter((z) => z.active).length} ativas
            </Badge>
          </CardHeader>
          <CardContent className="space-y-3">
            {zones.map((z) => (
              <div
                key={z.id}
                className="flex items-center justify-between gap-3 p-3 rounded-lg bg-bg-elevated border border-border"
              >
                <div className="min-w-0">
                  <div className="text-sm font-medium text-text-primary truncate">
                    {z.name} · {z.time}
                  </div>
                  <div className="text-xs text-text-muted truncate">{z.days}</div>
                </div>
                <Switch
                  checked={z.active}
                  onCheckedChange={() => handleToggle(z.id)}
                  aria-label={`Alternar ${z.name}`}
                />
              </div>
            ))}
          </CardContent>
        </Card>
      </div>

      <div className="mt-6 grid gap-4 lg:grid-cols-3">
        <BarChartCard
          className="lg:col-span-2"
          title="Histórico de Irrigação"
          subtitle="Consumo de água (litros) — últimos dias"
          data={data.history}
          dataKey="liters"
          xKey="day"
          unit=" L"
        />

        <Card>
          <CardHeader>
            <CardTitle>Economia de Água</CardTitle>
            <Badge variant="success" size="sm">
              <TrendingUp size={11} /> {data.saving.changePct}%
            </Badge>
          </CardHeader>
          <CardContent>
            <div className="flex items-start gap-3">
              <div className="size-10 rounded-full bg-[color:var(--accent-soft)] text-accent flex items-center justify-center shrink-0">
                <Droplets size={20} />
              </div>
              <div>
                <div className="text-3xl font-semibold tracking-display text-accent">
                  {data.saving.litersSaved} L
                </div>
                <div className="text-xs text-text-muted mt-1">
                  esta semana vs semana passada graças à programação inteligente e leituras de
                  umidade do solo.
                </div>
              </div>
            </div>
          </CardContent>
        </Card>
      </div>
    </>
  );
}

function StatusRow({
  icon,
  label,
  value,
}: {
  icon: React.ReactNode;
  label: string;
  value: string;
}) {
  return (
    <div className="flex items-center justify-between gap-3 p-2.5 rounded-lg bg-bg-elevated border border-border">
      <div className="flex items-center gap-2 text-text-muted text-sm">
        {icon}
        <span>{label}</span>
      </div>
      <span className="text-text-primary font-medium text-sm">{value}</span>
    </div>
  );
}
