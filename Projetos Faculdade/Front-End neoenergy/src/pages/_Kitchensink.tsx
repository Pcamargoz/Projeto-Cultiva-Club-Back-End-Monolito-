import { useState } from 'react';
import { Link } from 'react-router-dom';
import { Search, Sun, Zap } from 'lucide-react';
import { Button } from '@/components/ui/Button';
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '@/components/ui/Card';
import { Input } from '@/components/ui/Input';
import { PasswordInput } from '@/components/ui/PasswordInput';
import { Switch } from '@/components/ui/Switch';
import { Badge } from '@/components/ui/Badge';
import { Avatar } from '@/components/ui/Avatar';
import { Tabs } from '@/components/ui/Tabs';
import { Select } from '@/components/ui/Select';
import { Modal } from '@/components/ui/Modal';
import { Skeleton } from '@/components/ui/Skeleton';
import { Logo } from '@/components/Logo';
import { ThemeToggle } from '@/components/ThemeToggle';
import { useTheme } from '@/hooks/useTheme';

/**
 * Showcase de todos os primitives do design system.
 * Rota oculta `/_kitchensink` — não aparece na navegação.
 *
 * Use isto como referência antes de criar componentes novos.
 */
export function Kitchensink() {
  const [tab, setTab] = useState('botoes');
  const [pillTab, setPillTab] = useState('dia');
  const [switchOn, setSwitchOn] = useState(true);
  const [modalOpen, setModalOpen] = useState(false);
  const { theme } = useTheme();

  return (
    <div className="min-h-screen bg-bg-primary">
      <header className="h-16 border-b border-border flex items-center justify-between px-6 sticky top-0 bg-bg-primary/85 backdrop-blur z-10">
        <Link to="/" className="flex items-center gap-3">
          <Logo />
          <span className="text-xs text-text-subtle">/ kitchensink</span>
        </Link>
        <div className="flex items-center gap-3 text-xs text-text-muted">
          Tema atual: <code className="text-text-primary">{theme}</code>
          <ThemeToggle />
        </div>
      </header>

      <main className="mx-auto max-w-5xl px-6 py-10 space-y-10">
        <Section title="Tipografia & tokens">
          <div className="grid grid-cols-2 md:grid-cols-4 gap-3">
            {(
              [
                ['bg-primary', 'var(--bg-primary)'],
                ['bg-surface', 'var(--bg-surface)'],
                ['bg-elevated', 'var(--bg-elevated)'],
                ['border', 'var(--border)'],
                ['border-strong', 'var(--border-strong)'],
                ['accent', 'var(--accent)'],
                ['accent-soft', 'var(--accent-soft)'],
                ['text-primary', 'var(--text-primary)'],
              ] as const
            ).map(([name, value]) => (
              <div key={name} className="rounded-lg border border-border p-3 text-xs">
                <div
                  className="h-10 rounded-md mb-2 border border-border"
                  style={{ background: value }}
                />
                <p className="font-medium text-text-primary">{name}</p>
                <p className="text-text-subtle">{value}</p>
              </div>
            ))}
          </div>

          <div className="mt-5 grid sm:grid-cols-2 gap-4">
            <div className="space-y-1">
              <p className="display-num text-3xl">7.48 kWh</p>
              <p className="text-xl font-semibold">Display</p>
              <p className="text-md">Texto base</p>
              <p className="text-sm">Texto pequeno</p>
              <p className="text-xs text-text-muted">Texto extra pequeno (muted)</p>
              <p className="text-2xs text-text-subtle">Sutil</p>
            </div>
            <div className="space-y-2">
              <p className="text-sm text-success">Success — operação concluída</p>
              <p className="text-sm text-warning">Warning — atenção necessária</p>
              <p className="text-sm text-danger">Danger — algo deu errado</p>
              <p className="text-sm text-info">Info — apenas informativo</p>
            </div>
          </div>
        </Section>

        <Section title="Tabs">
          <Tabs
            items={[
              { id: 'botoes', label: 'Botões' },
              { id: 'inputs', label: 'Inputs' },
              { id: 'feedback', label: 'Feedback' },
            ]}
            value={tab}
            onChange={setTab}
          />
          <div className="mt-3">
            <Tabs
              variant="pills"
              size="sm"
              value={pillTab}
              onChange={setPillTab}
              items={[
                { id: 'dia', label: 'Dia' },
                { id: 'semana', label: 'Semana' },
                { id: 'mes', label: 'Mês' },
                { id: 'ano', label: 'Ano' },
              ]}
            />
          </div>
        </Section>

        <Section title="Botões">
          <div className="flex flex-wrap gap-3">
            <Button>Primary</Button>
            <Button variant="secondary">Secondary</Button>
            <Button variant="ghost">Ghost</Button>
            <Button variant="danger">Danger</Button>
            <Button variant="link">Link</Button>
            <Button leftIcon={<Zap size={16} />}>Com ícone</Button>
            <Button disabled>Desabilitado</Button>
          </div>
          <div className="flex flex-wrap gap-3 mt-3">
            <Button size="sm">SM</Button>
            <Button size="md">MD</Button>
            <Button size="lg">LG</Button>
          </div>
        </Section>

        <Section title="Inputs">
          <div className="grid sm:grid-cols-2 gap-4">
            <Input label="Email" placeholder="voce@neoenergy.com" leftIcon={<Search size={16} />} />
            <PasswordInput label="Senha" placeholder="••••••••" />
            <Select
              label="Período"
              options={[
                { value: 'dia', label: 'Dia' },
                { value: 'semana', label: 'Semana' },
                { value: 'mes', label: 'Mês' },
                { value: 'ano', label: 'Ano' },
              ]}
            />
            <Input label="Com erro" defaultValue="email-invalido" error="Email inválido" />
          </div>
        </Section>

        <Section title="Switch / Badge / Avatar">
          <div className="flex flex-wrap items-center gap-4">
            <Switch checked={switchOn} onCheckedChange={setSwitchOn} label="Ativo" />
            <Badge dot variant="success">
              Online
            </Badge>
            <Badge variant="warning">Atenção</Badge>
            <Badge variant="danger">Offline</Badge>
            <Badge variant="info">Info</Badge>
            <Badge variant="neutral">Neutro</Badge>
            <Badge variant="accent">
              <Sun size={10} /> Solar
            </Badge>
            <Avatar fallback="Pedro Camargo" />
            <Avatar size="lg" fallback="Ana Lima" />
          </div>
        </Section>

        <Section title="Card">
          <div className="grid md:grid-cols-2 gap-4">
            <Card>
              <CardHeader>
                <div>
                  <CardTitle>Energia gerada</CardTitle>
                  <CardDescription>Últimas 24h</CardDescription>
                </div>
                <Badge variant="accent">+18%</Badge>
              </CardHeader>
              <CardContent>
                <p className="display-num text-2xl">7.48 kWh</p>
                <p className="text-xs text-text-subtle mt-1">Acima da média semanal</p>
              </CardContent>
            </Card>
            <Card>
              <CardHeader>
                <CardTitle>Estado de loading</CardTitle>
              </CardHeader>
              <CardContent className="space-y-2">
                <Skeleton className="h-4 w-2/3" />
                <Skeleton className="h-4 w-1/2" />
                <Skeleton className="h-24 w-full" />
              </CardContent>
            </Card>
          </div>
        </Section>

        <Section title="Modal">
          <Button onClick={() => setModalOpen(true)}>Abrir modal</Button>
          <Modal
            open={modalOpen}
            onClose={() => setModalOpen(false)}
            title="Adicionar dispositivo"
            description="Conecte um novo sensor ou inversor à sua residência."
            footer={
              <>
                <Button variant="secondary" onClick={() => setModalOpen(false)}>
                  Cancelar
                </Button>
                <Button onClick={() => setModalOpen(false)}>Conectar</Button>
              </>
            }
          >
            <div className="space-y-3">
              <Input label="Nome do dispositivo" placeholder="Inversor sala" />
              <Select
                label="Tipo"
                options={[
                  { value: 'inversor', label: 'Inversor solar' },
                  { value: 'sensor-solo', label: 'Sensor de solo' },
                ]}
              />
            </div>
          </Modal>
        </Section>
      </main>
    </div>
  );
}

function Section({ title, children }: { title: string; children: React.ReactNode }) {
  return (
    <section>
      <h2 className="text-md font-semibold mb-4 text-text-primary border-b border-border pb-2">
        {title}
      </h2>
      {children}
    </section>
  );
}
