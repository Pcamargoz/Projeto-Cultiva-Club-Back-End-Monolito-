import { useMemo, useState } from 'react';
import { toast } from 'sonner';
import {
  SunMedium,
  Sprout,
  Droplets,
  Battery,
  Gauge,
  Plus,
  CircleAlert,
  WifiOff,
} from 'lucide-react';
import { PageHeader } from '@/components/layout/PageHeader';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/Card';
import { Tabs, type TabItem } from '@/components/ui/Tabs';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { Modal } from '@/components/ui/Modal';
import { Input } from '@/components/ui/Input';
import { Select } from '@/components/ui/Select';
import { DeviceRow, type DeviceStatus } from '@/components/domain/DeviceRow';

/**
 * Dados visuais inline (mock visual).
 *
 * Quando o backend estiver pronto, basta substituir esta constante por
 * `useEffect` + `fetch()` — a estrutura da página permanece idêntica.
 */
type DeviceKey = 'inversor' | 'solo' | 'irrigacao' | 'bateria' | 'medidor';

interface DeviceData {
  id: DeviceKey;
  name: string;
  model: string;
  status: DeviceStatus;
  icon: typeof SunMedium;
  metric: { label: string; value: number; kind: 'battery' | 'signal' };
}

const DEVICES: DeviceData[] = [
  {
    id: 'inversor',
    name: 'Inversor Solar',
    model: 'SunGrow 5kW',
    status: 'online',
    icon: SunMedium,
    metric: { label: 'sinal', value: 98, kind: 'signal' },
  },
  {
    id: 'solo',
    name: 'Sensor de Solo',
    model: 'SoilTech Pro',
    status: 'online',
    icon: Sprout,
    metric: { label: 'sinal', value: 85, kind: 'signal' },
  },
  {
    id: 'irrigacao',
    name: 'Controlador de Irrigação',
    model: 'AquaSmart',
    status: 'online',
    icon: Droplets,
    metric: { label: 'sinal', value: 100, kind: 'signal' },
  },
  {
    id: 'bateria',
    name: 'Bateria Residencial',
    model: 'EnergyStore Pro',
    status: 'online',
    icon: Battery,
    metric: { label: 'carga', value: 82, kind: 'battery' },
  },
  {
    id: 'medidor',
    name: 'Medidor de Energia',
    model: 'Energy Meter Pro',
    status: 'online',
    icon: Gauge,
    metric: { label: 'sinal', value: 95, kind: 'signal' },
  },
];

type FilterId = 'todos' | 'online' | 'offline' | 'alertas';

const FILTERS: TabItem[] = [
  { id: 'todos', label: 'Todos' },
  { id: 'online', label: 'Online' },
  { id: 'offline', label: 'Offline' },
  { id: 'alertas', label: 'Alertas' },
];

const TYPE_OPTIONS = [
  { value: 'solar', label: 'Inversor Solar' },
  { value: 'soil', label: 'Sensor de Solo' },
  { value: 'irrigation', label: 'Controlador de Irrigação' },
  { value: 'battery', label: 'Bateria' },
  { value: 'meter', label: 'Medidor de Energia' },
];

function EmptyState({ filter }: { filter: FilterId }) {
  const Icon = filter === 'alertas' ? CircleAlert : WifiOff;
  const message =
    filter === 'alertas'
      ? 'Nenhum dispositivo com alertas — tudo certo por aqui.'
      : 'Nenhum dispositivo offline no momento.';

  return (
    <div className="flex flex-col items-center justify-center text-center py-12 px-4">
      <div className="inline-flex h-12 w-12 items-center justify-center rounded-full bg-bg-elevated text-text-muted">
        <Icon size={20} />
      </div>
      <p className="mt-3 text-sm text-text-primary font-medium">{message}</p>
      <p className="text-xs text-text-muted mt-1">
        Conecte mais dispositivos para enriquecer seu painel.
      </p>
    </div>
  );
}

export function Dispositivos() {
  const [filter, setFilter] = useState<FilterId>('todos');
  const [open, setOpen] = useState(false);
  const [form, setForm] = useState({ nome: '', tipo: 'solar' });

  const filtered = useMemo(() => {
    if (filter === 'todos') return DEVICES;
    if (filter === 'online') return DEVICES.filter((d) => d.status === 'online');
    if (filter === 'offline') return DEVICES.filter((d) => d.status === 'offline');
    return DEVICES.filter((d) => d.status === 'alert');
  }, [filter]);

  function handleConectar() {
    setOpen(false);
    toast.success('Dispositivo conectado', {
      description: form.nome ? `${form.nome} adicionado à sua casa` : undefined,
    });
    setForm({ nome: '', tipo: 'solar' });
  }

  return (
    <>
      <PageHeader
        title="Dispositivos"
        subtitle="Gerencie todos os dispositivos da sua casa"
        actions={
          <Button
            variant="primary"
            size="md"
            leftIcon={<Plus size={16} />}
            onClick={() => setOpen(true)}
          >
            Adicionar
          </Button>
        }
      />

      <div className="grid gap-4 lg:grid-cols-3">
        {/* Lista */}
        <Card className="lg:col-span-2">
          <CardHeader className="flex-col sm:flex-row gap-3 items-stretch sm:items-center">
            <div className="flex items-center gap-3">
              <CardTitle>Lista de Dispositivos</CardTitle>
              <Badge variant="accent" size="sm">
                {filtered.length}
              </Badge>
            </div>
            <Tabs
              items={FILTERS}
              value={filter}
              onChange={(id) => setFilter(id as FilterId)}
              variant="pills"
              size="sm"
              className="sm:ml-auto"
            />
          </CardHeader>
          <CardContent className="space-y-1">
            {filtered.length === 0 ? (
              <div>
                <EmptyState filter={filter} />
                <div className="flex justify-center pb-2">
                  <Button variant="secondary" size="sm" leftIcon={<Plus size={14} />} onClick={() => setOpen(true)}>
                    Adicionar dispositivo
                  </Button>
                </div>
              </div>
            ) : (
              <ul className="divide-y divide-border/60">
                {filtered.map((d) => {
                  const Icon = d.icon;
                  return (
                    <li key={d.id}>
                      <DeviceRow
                        icon={<Icon size={18} />}
                        name={d.name}
                        model={d.model}
                        status={d.status}
                        metric={d.metric}
                        onClick={() => toast(`Abrir ${d.name}`, { description: d.model })}
                      />
                    </li>
                  );
                })}
              </ul>
            )}
          </CardContent>
        </Card>

        {/* Adicionar */}
        <Card className="border-dashed border-border-strong bg-bg-surface/40 flex flex-col items-center justify-center text-center p-6 min-h-[260px]">
          <div className="inline-flex h-14 w-14 items-center justify-center rounded-full bg-accent-soft text-accent">
            <Plus size={26} />
          </div>
          <p className="mt-3 text-sm font-semibold text-text-primary">
            Conecte um novo dispositivo
          </p>
          <p className="mt-1 text-xs text-text-muted max-w-[220px]">
            Adicione sensores, inversores ou medidores para visualizar tudo num só lugar.
          </p>
          <Button
            className="mt-4"
            variant="primary"
            leftIcon={<Plus size={16} />}
            onClick={() => setOpen(true)}
          >
            Adicionar dispositivo
          </Button>
        </Card>
      </div>

      <Modal
        open={open}
        onClose={() => setOpen(false)}
        title="Conectar novo dispositivo"
        description="Preencha os dados básicos. O pareamento real acontece via Bluetooth ou QR Code no app."
        footer={
          <>
            <Button variant="ghost" onClick={() => setOpen(false)}>
              Cancelar
            </Button>
            <Button variant="primary" onClick={handleConectar}>
              Conectar
            </Button>
          </>
        }
      >
        <div className="space-y-4">
          <Input
            label="Nome do dispositivo"
            placeholder="Ex: Inversor da garagem"
            value={form.nome}
            onChange={(e) => setForm((f) => ({ ...f, nome: e.target.value }))}
          />
          <Select
            label="Tipo"
            options={TYPE_OPTIONS}
            value={form.tipo}
            onChange={(e) => setForm((f) => ({ ...f, tipo: e.target.value }))}
          />
        </div>
      </Modal>
    </>
  );
}
