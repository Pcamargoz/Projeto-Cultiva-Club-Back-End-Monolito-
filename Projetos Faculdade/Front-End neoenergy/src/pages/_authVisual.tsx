import { motion } from 'framer-motion';
import { Sun, Droplets, Leaf, Sprout } from 'lucide-react';

/**
 * Painel decorativo (lado direito) compartilhado por Login e Cadastro.
 * Mostra a aspiração visual do produto sem precisar de imagem externa.
 */
export function AuthVisual() {
  return (
    <aside
      aria-hidden
      className="hidden lg:flex relative overflow-hidden bg-bg-surface border-l border-border"
    >
      <div className="absolute inset-0 bg-hero-gradient" />
      <div
        className="absolute inset-0 opacity-[0.06]"
        style={{
          backgroundImage:
            'linear-gradient(var(--text-primary) 1px, transparent 1px), linear-gradient(90deg, var(--text-primary) 1px, transparent 1px)',
          backgroundSize: '48px 48px',
        }}
      />

      <div className="relative w-full flex flex-col justify-between p-12">
        <span className="inline-flex items-center gap-2 self-start px-3 py-1 rounded-full bg-accent-soft text-accent text-xs font-medium border border-accent/20">
          <span className="inline-block h-1.5 w-1.5 rounded-full bg-accent" />
          Casa inteligente · Em tempo real
        </span>

        <div className="space-y-4">
          <motion.div
            initial={{ opacity: 0, y: 12 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.5, delay: 0.1 }}
            className="rounded-xl bg-bg-elevated/80 backdrop-blur border border-border p-5"
          >
            <div className="flex items-center gap-2 text-xs text-text-muted">
              <Sun size={14} className="text-accent" />
              Geração solar agora
            </div>
            <p className="display-num text-3xl mt-2 text-text-primary">7.48 kWh</p>
            <p className="text-xs text-text-subtle mt-1">+18% acima da média semanal</p>
          </motion.div>

          <div className="grid grid-cols-3 gap-3">
            {[
              { icon: Droplets, label: 'Umidade', value: '68%' },
              { icon: Leaf, label: 'pH solo', value: '6.4' },
              { icon: Sprout, label: 'Cultivo', value: 'Ideal' },
            ].map(({ icon: Icon, label, value }, i) => (
              <motion.div
                key={label}
                initial={{ opacity: 0, y: 12 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ duration: 0.5, delay: 0.2 + i * 0.06 }}
                className="rounded-xl bg-bg-elevated/80 backdrop-blur border border-border p-4"
              >
                <Icon size={14} className="text-accent" />
                <p className="display-num text-md mt-2 text-text-primary">{value}</p>
                <p className="text-2xs text-text-subtle">{label}</p>
              </motion.div>
            ))}
          </div>
        </div>

        <blockquote className="text-sm text-text-muted max-w-xs">
          “Consigo enxergar a saúde da minha casa em segundos.” —
          <span className="text-text-primary"> Helena, cliente NeoEnergy</span>
        </blockquote>
      </div>
    </aside>
  );
}
