import { useState, type FormEvent } from 'react';
import { toast } from 'sonner';
import { CreditCard, Sparkles } from 'lucide-react';
import { PageHeader } from '@/components/layout/PageHeader';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/Card';
import { Tabs, type TabItem } from '@/components/ui/Tabs';
import { Input } from '@/components/ui/Input';
import { Button } from '@/components/ui/Button';
import { Switch } from '@/components/ui/Switch';
import { Badge } from '@/components/ui/Badge';
import { useTheme } from '@/hooks/useTheme';

/**
 * Dados visuais inline.
 *
 * Quando o backend estiver pronto, trocar leitura/escrita por
 * `useEffect` + `fetch()` (perfil, preferências, plano).
 */
const DEFAULT_PROFILE = {
  nome: 'Carlos Silva',
  email: 'carlos@email.com',
  telefone: '(11) 99999-9999',
};

const TABS: TabItem[] = [
  { id: 'perfil', label: 'Perfil' },
  { id: 'residencias', label: 'Residências' },
  { id: 'notificacoes', label: 'Notificações' },
  { id: 'sistema', label: 'Sistema' },
  { id: 'plano', label: 'Plano' },
];

export function Configuracoes() {
  const [tab, setTab] = useState('perfil');

  return (
    <>
      <PageHeader title="Configurações" subtitle="Personalize sua experiência" />

      <Tabs items={TABS} value={tab} onChange={setTab} className="mb-6" />

      {tab === 'perfil' ? <PerfilTab /> : <PlaceholderTab tab={tab} />}
    </>
  );
}

function PerfilTab() {
  const { theme, toggle: toggleTheme } = useTheme();
  const [profile, setProfile] = useState(DEFAULT_PROFILE);
  const [prefs, setPrefs] = useState({ email: true, push: true });

  function handleSubmit(e: FormEvent) {
    e.preventDefault();
    toast.success('Alterações salvas', {
      description: 'Suas informações foram atualizadas.',
    });
  }

  function handleGerenciarPlano() {
    toast('Em breve', {
      description: 'A área de gerenciamento de plano ainda não está disponível.',
    });
  }

  return (
    <div className="grid gap-4 lg:grid-cols-3">
      {/* Informações Pessoais */}
      <Card className="lg:col-span-2">
        <CardHeader>
          <CardTitle>Informações Pessoais</CardTitle>
        </CardHeader>
        <CardContent>
          <form className="space-y-4" onSubmit={handleSubmit}>
            <Input
              label="Nome"
              value={profile.nome}
              onChange={(e) => setProfile({ ...profile, nome: e.target.value })}
            />
            <Input
              label="E-mail"
              type="email"
              value={profile.email}
              onChange={(e) => setProfile({ ...profile, email: e.target.value })}
            />
            <Input
              label="Telefone"
              value={profile.telefone}
              onChange={(e) => setProfile({ ...profile, telefone: e.target.value })}
            />
            <div className="pt-2">
              <Button type="submit" variant="primary">
                Salvar alterações
              </Button>
            </div>
          </form>
        </CardContent>
      </Card>

      <div className="space-y-4">
        {/* Plano Atual */}
        <Card>
          <CardHeader>
            <CardTitle>Plano Atual</CardTitle>
            <Badge variant="accent" size="sm">
              <Sparkles size={11} /> Pro
            </Badge>
          </CardHeader>
          <CardContent className="space-y-3">
            <div className="flex items-baseline gap-1">
              <span className="display-num text-2xl text-text-primary">R$ 29,90</span>
              <span className="text-xs text-text-subtle">/mês</span>
            </div>
            <p className="text-xs text-text-muted">
              Próxima cobrança em <span className="text-text-primary">20/06/2024</span>
            </p>
            <Button
              variant="secondary"
              fullWidth
              leftIcon={<CreditCard size={14} />}
              onClick={handleGerenciarPlano}
            >
              Gerenciar Plano
            </Button>
          </CardContent>
        </Card>

        {/* Preferências */}
        <Card>
          <CardHeader>
            <CardTitle>Preferências</CardTitle>
          </CardHeader>
          <CardContent className="space-y-3">
            <PrefRow
              label="Notificações por e-mail"
              hint="Receba resumos diários e alertas críticos."
              checked={prefs.email}
              onCheckedChange={(v) => setPrefs({ ...prefs, email: v })}
            />
            <PrefRow
              label="Notificações push"
              hint="Alertas em tempo real no celular."
              checked={prefs.push}
              onCheckedChange={(v) => setPrefs({ ...prefs, push: v })}
            />
            <PrefRow
              label="Modo escuro"
              hint="Tema da interface."
              checked={theme === 'dark'}
              onCheckedChange={() => toggleTheme()}
            />
          </CardContent>
        </Card>
      </div>
    </div>
  );
}

interface PrefRowProps {
  label: string;
  hint?: string;
  checked: boolean;
  onCheckedChange: (v: boolean) => void;
}

function PrefRow({ label, hint, checked, onCheckedChange }: PrefRowProps) {
  return (
    <div className="flex items-center justify-between gap-3 py-1">
      <div className="min-w-0">
        <div className="text-sm font-medium text-text-primary">{label}</div>
        {hint ? <div className="text-xs text-text-muted">{hint}</div> : null}
      </div>
      <Switch checked={checked} onCheckedChange={onCheckedChange} label={label} />
    </div>
  );
}

const PLACEHOLDER_TITLES: Record<string, string> = {
  residencias: 'Residências',
  notificacoes: 'Notificações',
  sistema: 'Sistema',
  plano: 'Plano',
};

function PlaceholderTab({ tab }: { tab: string }) {
  const title = PLACEHOLDER_TITLES[tab] ?? 'Em breve';
  return (
    <Card>
      <CardContent className="py-10 text-center">
        <p className="text-sm font-semibold text-text-primary">{title}</p>
        <p className="mt-1 text-xs text-text-muted">
          Esta seção estará disponível em breve.
        </p>
      </CardContent>
    </Card>
  );
}
