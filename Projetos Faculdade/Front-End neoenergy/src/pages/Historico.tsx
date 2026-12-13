import { useState } from 'react';
import {
  SunMedium,
  Droplets,
  Sprout,
  Cpu,
  Calendar,
  TriangleAlert,
} from 'lucide-react';
import { PageHeader } from '@/components/layout/PageHeader';
import { Card, CardContent } from '@/components/ui/Card';
import { Tabs, type TabItem } from '@/components/ui/Tabs';
import { Select } from '@/components/ui/Select';
import { Button } from '@/components/ui/Button';
import {
  EventTimelineItem,
  type EventIconColor,
} from '@/components/domain/EventTimelineItem';

type EventKind = 'evento' | 'alerta';

interface HistoryEvent {
  id: string;
  time: string;
  title: string;
  description: string;
  icon: typeof SunMedium;
  iconColor: EventIconColor;
  kind: EventKind;
}

/**
 * Dados visuais inline (mock visual).
 *
 * Backend pronto → trocar por `useEffect` + `fetch()`. Estrutura igual.
 */
const HOJE_EVENTS: HistoryEvent[] = [
  {
    id: 'e1',
    time: '10:30',
    title: 'Energia Solar',
    description: 'Geração de 7.48 kWh registrada',
    icon: SunMedium,
    iconColor: 'accent',
    kind: 'evento',
  },
  {
    id: 'e2',
    time: '09:15',
    title: 'Irrigação',
    description: 'Rega manual ativada por 20 min',
    icon: Droplets,
    iconColor: 'info',
    kind: 'evento',
  },
  {
    id: 'e3',
    time: '08:45',
    title: 'Solo',
    description: 'Umidade do solo: 68% (Ideal)',
    icon: Sprout,
    iconColor: 'success',
    kind: 'evento',
  },
  {
    id: 'e4',
    time: '07:30',
    title: 'Sistema',
    description: 'Todos os sistemas estão operando normalmente',
    icon: Cpu,
    iconColor: 'muted',
    kind: 'evento',
  },
];

const ALERTS: HistoryEvent[] = [
  {
    id: 'a1',
    time: '06:12',
    title: 'Bateria baixa',
    description: 'Sensor de Solo (SoilTech Pro) com 18% de bateria',
    icon: TriangleAlert,
    iconColor: 'warning',
    kind: 'alerta',
  },
];

const DEVICE_OPTIONS = [
  { value: 'all', label: 'Todos os dispositivos' },
  { value: 'inversor', label: 'Inversor Solar' },
  { value: 'solo', label: 'Sensor de Solo' },
  { value: 'irrigacao', label: 'Controlador de Irrigação' },
  { value: 'bateria', label: 'Bateria Residencial' },
];

const PERIOD_OPTIONS = [
  { value: '7d', label: '13/05/2024 - 20/05/2024' },
  { value: '30d', label: 'Últimos 30 dias' },
  { value: '90d', label: 'Últimos 90 dias' },
];

const TABS: TabItem[] = [
  { id: 'resumo', label: 'Resumo' },
  { id: 'eventos', label: 'Eventos' },
  { id: 'alertas', label: 'Alertas' },
];

export function Historico() {
  const [tab, setTab] = useState('resumo');
  const [device, setDevice] = useState('all');
  const [period, setPeriod] = useState('7d');

  let items: HistoryEvent[];
  if (tab === 'alertas') {
    items = ALERTS;
  } else if (tab === 'eventos') {
    items = HOJE_EVENTS;
  } else {
    items = [...HOJE_EVENTS, ...ALERTS];
  }

  return (
    <>
      <PageHeader
        title="Histórico"
        subtitle="Veja o histórico completo das suas atividades"
      />

      {/* Filtros */}
      <div className="grid gap-3 sm:grid-cols-2 lg:max-w-2xl mb-4">
        <Select
          options={DEVICE_OPTIONS}
          value={device}
          onChange={(e) => setDevice(e.target.value)}
        />
        <Select
          options={PERIOD_OPTIONS}
          value={period}
          onChange={(e) => setPeriod(e.target.value)}
        />
      </div>

      <Tabs items={TABS} value={tab} onChange={setTab} className="mb-6" />

      <Card>
        <CardContent className="pt-5">
          <div className="flex items-center gap-2 mb-5">
            <Calendar size={14} className="text-text-muted" />
            <h3 className="text-sm font-semibold text-text-primary">
              Hoje · 20 de Maio, 2024
            </h3>
          </div>

          {items.length === 0 ? (
            <p className="text-sm text-text-muted text-center py-8">
              Nenhum evento neste período.
            </p>
          ) : (
            <div className="relative">
              {items.map((evt, i) => {
                const Icon = evt.icon;
                return (
                  <EventTimelineItem
                    key={evt.id}
                    time={evt.time}
                    icon={<Icon size={16} />}
                    iconColor={evt.iconColor}
                    title={evt.title}
                    description={evt.description}
                    last={i === items.length - 1}
                  />
                );
              })}
            </div>
          )}
        </CardContent>
      </Card>

      <div className="mt-6">
        <Button variant="ghost" fullWidth>
          Carregar mais eventos
        </Button>
      </div>
    </>
  );
}
