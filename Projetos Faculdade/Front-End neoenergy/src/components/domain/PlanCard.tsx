import { motion } from 'framer-motion';
import { Check, Sparkles } from 'lucide-react';
import { Button } from '@/components/ui/Button';
import { cn } from '@/lib/cn';

export interface PlanCardProps {
  name: string;
  /** Já formatado (ex: "R$29,90" ou "Grátis"). */
  price: string;
  period?: string;
  features: string[];
  cta: string;
  /** Destaca como variante "mais popular". */
  featured?: boolean;
  /** Texto do badge superior (default "Mais popular" se `featured`). */
  badge?: string;
  tagline?: string;
  onSelect?: () => void;
  loading?: boolean;
  disabled?: boolean;
}

/**
 * Cartão de plano reutilizável (Cadastro, Configurações, Landing).
 *
 * Visualmente alinhado ao mockup: borda lime no plano em destaque, glow sutil,
 * lista de features com check verde.
 */
export function PlanCard({
  name,
  price,
  period,
  features,
  cta,
  featured = false,
  badge,
  tagline,
  onSelect,
  loading = false,
  disabled = false,
}: PlanCardProps) {
  const badgeLabel = badge ?? (featured ? 'Mais popular' : undefined);

  return (
    <motion.div
      whileHover={{ y: -3 }}
      transition={{ duration: 0.2 }}
      className={cn(
        'relative rounded-xl border p-5 flex flex-col gap-4',
        featured
          ? 'bg-bg-surface border-accent/40 shadow-glow'
          : 'bg-bg-surface border-border hover:border-border-strong',
      )}
    >
      {badgeLabel ? (
        <span className="absolute -top-2.5 left-5 inline-flex items-center gap-1 px-2 py-0.5 rounded-full bg-accent text-on-accent text-2xs font-semibold">
          <Sparkles size={10} />
          {badgeLabel}
        </span>
      ) : null}

      <div>
        <p className="text-sm font-semibold text-text-primary">{name}</p>
        {tagline ? <p className="text-xs text-text-muted">{tagline}</p> : null}
      </div>

      <div>
        <span className="display-num text-2xl text-text-primary">{price}</span>
        {period ? <span className="text-xs text-text-subtle ml-1">{period}</span> : null}
      </div>

      <ul className="flex-1 space-y-2">
        {features.map((f) => (
          <li key={f} className="flex items-start gap-2 text-xs text-text-muted">
            <Check size={14} className="text-accent mt-0.5 shrink-0" />
            <span>{f}</span>
          </li>
        ))}
      </ul>

      {onSelect ? (
        <Button
          variant={featured ? 'primary' : 'secondary'}
          fullWidth
          onClick={onSelect}
          disabled={loading || disabled}
        >
          {loading ? 'Carregando…' : cta}
        </Button>
      ) : (
        <Button variant={featured ? 'primary' : 'secondary'} fullWidth disabled>
          {cta}
        </Button>
      )}
    </motion.div>
  );
}
