import { useMemo, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { motion } from 'framer-motion';
import { ArrowLeft, Check, Sparkles } from 'lucide-react';
import { Button } from '@/components/ui/Button';
import { Logo } from '@/components/Logo';
import { ThemeToggle } from '@/components/ThemeToggle';
import { Switch } from '@/components/ui/Switch';
import { useAuth } from '@/hooks/useAuth';
import { cn } from '@/lib/cn';
import { AuthVisual } from './_authVisual';

type Cycle = 'mensal' | 'anual';
type PlanId = 'normal' | 'pro';

interface Plan {
  id: PlanId;
  name: string;
  tagline: string;
  monthly: number;
  yearly: number;
  badge?: string;
  features: string[];
  cta: string;
}

const plans: Plan[] = [
  {
    id: 'normal',
    name: 'Normal',
    tagline: 'Comece sem custo',
    monthly: 0,
    yearly: 0,
    features: [
      'Monitoramento de até 5 dispositivos',
      'Painel de energia solar',
      'Alertas básicos por email',
      'Histórico de 30 dias',
    ],
    cta: 'Começar grátis',
  },
  {
    id: 'pro',
    name: 'Pro',
    tagline: 'Tudo, sem limites',
    monthly: 29.9,
    yearly: 24.9,
    badge: 'Mais popular',
    features: [
      'Dispositivos ilimitados',
      'Irrigação e solo inteligentes',
      'Automações avançadas',
      'Histórico completo + exportação',
      'Suporte prioritário',
    ],
    cta: 'Experimentar 7 dias grátis',
  },
];

function formatBRL(value: number): string {
  if (value === 0) return 'R$0';
  return value.toLocaleString('pt-BR', {
    style: 'currency',
    currency: 'BRL',
    minimumFractionDigits: 2,
  });
}

export function Cadastro() {
  const navigate = useNavigate();
  const { register } = useAuth();
  const [cycle, setCycle] = useState<Cycle>('mensal');
  const [submitting, setSubmitting] = useState<PlanId | null>(null);

  const yearlyDiscount = useMemo(() => {
    const proSavings = (plans[1].monthly - plans[1].yearly) * 12;
    return Math.round((proSavings / (plans[1].monthly * 12)) * 100);
  }, []);

  async function handleSelect(planId: PlanId) {
    setSubmitting(planId);
    try {
      // Mock: cadastro instantâneo com email gerado. Em produção essa página
      // pediria nome/email/senha — mantemos simples para o fluxo do Agent 1.
      await register(
        'Novo Usuário',
        `usuario+${Date.now()}@neoenergy.com`,
        'senha-temporaria-mock',
      );
      navigate('/app/dashboard', { replace: true });
    } catch {
      // fallback: manda pro login se algo der errado
      navigate('/login');
    } finally {
      setSubmitting(null);
    }
  }

  return (
    <div className="min-h-screen grid lg:grid-cols-[1.05fr_1fr]">
      <div className="relative flex flex-col bg-bg-primary px-6 sm:px-12 py-8">
        <div className="flex items-center justify-between">
          <Link
            to="/"
            className="inline-flex items-center gap-1.5 text-sm text-text-muted hover:text-text-primary transition-colors"
          >
            <ArrowLeft size={16} />
            Voltar
          </Link>
          <div className="flex items-center gap-3">
            <Logo />
            <ThemeToggle />
          </div>
        </div>

        <div className="flex-1 flex items-center justify-center">
          <div className="w-full max-w-xl py-10">
            <h1 className="text-2xl font-semibold tracking-display">Crie sua conta</h1>
            <p className="mt-2 text-sm text-text-muted">
              Escolha o plano ideal para a sua casa inteligente. Sem compromisso — cancele quando
              quiser.
            </p>

            <div className="mt-6 inline-flex items-center gap-3 rounded-lg border border-border bg-bg-surface px-3 py-2">
              <span
                className={cn(
                  'text-xs font-medium',
                  cycle === 'mensal' ? 'text-text-primary' : 'text-text-muted',
                )}
              >
                Mensal
              </span>
              <Switch
                checked={cycle === 'anual'}
                onCheckedChange={(checked) => setCycle(checked ? 'anual' : 'mensal')}
                label="Alternar ciclo de cobrança"
              />
              <span
                className={cn(
                  'text-xs font-medium',
                  cycle === 'anual' ? 'text-text-primary' : 'text-text-muted',
                )}
              >
                Anual
              </span>
              <span className="text-2xs text-accent font-medium">Economize {yearlyDiscount}%</span>
            </div>

            <div className="mt-6 grid sm:grid-cols-2 gap-4">
              {plans.map((plan) => (
                <PlanCard
                  key={plan.id}
                  plan={plan}
                  cycle={cycle}
                  loading={submitting === plan.id}
                  onSelect={() => handleSelect(plan.id)}
                />
              ))}
            </div>

            <p className="mt-6 text-center text-sm text-text-muted">
              Já tem uma conta?{' '}
              <Link to="/login" className="text-accent hover:text-accent-hover font-medium">
                Entrar
              </Link>
            </p>
          </div>
        </div>
      </div>

      <AuthVisual />
    </div>
  );
}

interface PlanCardProps {
  plan: Plan;
  cycle: Cycle;
  loading: boolean;
  onSelect: () => void;
}

function PlanCard({ plan, cycle, loading, onSelect }: PlanCardProps) {
  const price = cycle === 'mensal' ? plan.monthly : plan.yearly;
  const pro = plan.id === 'pro';
  return (
    <motion.div
      whileHover={{ y: -3 }}
      transition={{ duration: 0.2 }}
      className={cn(
        'relative rounded-xl border p-5 flex flex-col gap-4',
        pro
          ? 'bg-bg-surface border-accent/40 shadow-glow'
          : 'bg-bg-surface border-border hover:border-border-strong',
      )}
    >
      {plan.badge ? (
        <span className="absolute -top-2.5 left-5 inline-flex items-center gap-1 px-2 py-0.5 rounded-full bg-accent text-[#0A0F0A] text-2xs font-semibold">
          <Sparkles size={10} />
          {plan.badge}
        </span>
      ) : null}

      <div>
        <p className="text-sm font-semibold text-text-primary">{plan.name}</p>
        <p className="text-xs text-text-muted">{plan.tagline}</p>
      </div>

      <div>
        <span className="display-num text-2xl text-text-primary">
          {price === 0 ? 'R$0' : formatBRL(price)}
        </span>
        {price > 0 ? <span className="text-xs text-text-subtle ml-1">/mês</span> : null}
        {price === 0 ? <p className="text-xs text-text-subtle mt-1">grátis para sempre</p> : null}
      </div>

      <ul className="flex-1 space-y-2">
        {plan.features.map((f) => (
          <li key={f} className="flex items-start gap-2 text-xs text-text-muted">
            <Check size={14} className="text-accent mt-0.5 shrink-0" />
            <span>{f}</span>
          </li>
        ))}
      </ul>

      <Button
        variant={pro ? 'primary' : 'secondary'}
        fullWidth
        onClick={onSelect}
        disabled={loading}
      >
        {loading ? 'Criando conta…' : plan.cta}
      </Button>
    </motion.div>
  );
}
