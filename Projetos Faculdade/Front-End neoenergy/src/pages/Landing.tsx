import { Link } from 'react-router-dom';
import { motion } from 'framer-motion';
import {
  ArrowRight,
  ShieldCheck,
  Sliders,
  Leaf,
  Sun,
  Droplets,
  Sprout,
  Activity,
  PlayCircle,
} from 'lucide-react';
import { Button } from '@/components/ui/Button';
import { Logo } from '@/components/Logo';
import { ThemeToggle } from '@/components/ThemeToggle';

const navLinks = [
  { label: 'Início', href: '#' },
  { label: 'Recursos', href: '#recursos' },
  { label: 'Soluções', href: '#solucoes' },
  { label: 'Como funciona', href: '#como-funciona' },
  { label: 'Preços', href: '#precos' },
];

const featurePills = [
  { icon: ShieldCheck, label: 'Segurança' },
  { icon: Sliders, label: 'Controle' },
  { icon: Leaf, label: 'Sustentável' },
];

const heroTiles = [
  {
    icon: Sun,
    title: 'Energia Solar',
    value: '7.48 kWh',
    sub: 'Gerados hoje',
  },
  {
    icon: Droplets,
    title: 'Irrigação',
    value: '68%',
    sub: 'Umidade do solo',
  },
  {
    icon: Sprout,
    title: 'Qualidade do solo',
    value: 'pH 6.4',
    sub: 'Ideal para cultivo',
  },
  {
    icon: Activity,
    title: 'Automações',
    value: '12 ativas',
    sub: 'Rodando agora',
  },
];

export function Landing() {
  return (
    <div className="min-h-screen bg-bg-primary text-text-primary">
      <Header />

      <main>
        <Hero />
        <FeatureSection />
      </main>

      <Footer />
    </div>
  );
}

function Header() {
  return (
    <header className="sticky top-0 z-30 backdrop-blur-md bg-bg-primary/80 border-b border-border">
      <div className="mx-auto max-w-6xl px-6 h-16 flex items-center justify-between">
        <Link to="/" aria-label="NeoEnergy — início" className="flex items-center">
          <Logo />
        </Link>

        <nav className="hidden md:flex items-center gap-1">
          {navLinks.map((link) => (
            <a
              key={link.label}
              href={link.href}
              className="px-3 py-1.5 rounded-md text-sm text-text-muted hover:text-text-primary hover:bg-bg-elevated transition-colors"
            >
              {link.label}
            </a>
          ))}
        </nav>

        <div className="flex items-center gap-2">
          <ThemeToggle />
          <Link to="/login">
            <Button variant="ghost" size="sm">
              Entrar
            </Button>
          </Link>
          <Link to="/cadastro">
            <Button size="sm">Criar conta</Button>
          </Link>
        </div>
      </div>
    </header>
  );
}

function Hero() {
  return (
    <section className="relative overflow-hidden">
      <div className="absolute inset-0 bg-hero-gradient pointer-events-none" aria-hidden />
      <div className="absolute inset-0 [mask-image:radial-gradient(60%_60%_at_50%_30%,#000_50%,transparent_100%)] pointer-events-none">
        <div
          className="absolute inset-0 opacity-[0.06]"
          style={{
            backgroundImage:
              'linear-gradient(var(--text-primary) 1px, transparent 1px), linear-gradient(90deg, var(--text-primary) 1px, transparent 1px)',
            backgroundSize: '48px 48px',
          }}
          aria-hidden
        />
      </div>

      <div className="relative mx-auto max-w-6xl px-6 pt-20 pb-24 grid lg:grid-cols-[1.05fr_1fr] gap-12 items-center">
        <motion.div
          initial={{ opacity: 0, y: 16 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.5 }}
        >
          <span className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-accent-soft text-accent text-xs font-medium border border-accent/20">
            <span className="inline-block h-1.5 w-1.5 rounded-full bg-accent" />
            Sua casa inteligente, em tempo real
          </span>

          <h1 className="mt-6 text-3xl md:text-[3.25rem] leading-[1.05] font-semibold tracking-display text-balance">
            Sua casa.{' '}
            <span className="text-accent">Sua energia.</span>
            <br />
            Seu controle.
          </h1>

          <p className="mt-5 text-md text-text-muted max-w-xl text-balance">
            Monitore energia solar, irrigação inteligente e qualidade do solo da sua residência em
            um painel só — com automações que economizam recursos e o tempo que você passa
            cuidando deles.
          </p>

          <div className="mt-8 flex flex-wrap items-center gap-3">
            <Link to="/cadastro">
              <Button size="lg" rightIcon={<ArrowRight size={18} />}>
                Criar sua conta grátis
              </Button>
            </Link>
            <Button
              size="lg"
              variant="secondary"
              leftIcon={<PlayCircle size={18} />}
              onClick={() =>
                document.getElementById('recursos')?.scrollIntoView({ behavior: 'smooth' })
              }
            >
              Ver demonstração
            </Button>
          </div>

          <div className="mt-8 flex flex-wrap items-center gap-2">
            {featurePills.map(({ icon: Icon, label }) => (
              <span
                key={label}
                className="inline-flex items-center gap-2 px-3 py-1.5 rounded-full text-xs text-text-muted bg-bg-surface border border-border"
              >
                <Icon size={14} className="text-accent" />
                {label}
              </span>
            ))}
          </div>
        </motion.div>

        <HeroVisual />
      </div>
    </section>
  );
}

function HeroVisual() {
  return (
    <motion.div
      initial={{ opacity: 0, scale: 0.96 }}
      animate={{ opacity: 1, scale: 1 }}
      transition={{ duration: 0.6, delay: 0.1 }}
      className="relative"
    >
      <div className="absolute -inset-6 bg-gradient-to-br from-accent/15 via-transparent to-info/10 blur-3xl pointer-events-none" />
      <div className="relative rounded-2xl border border-border bg-bg-surface/80 backdrop-blur p-5 shadow-2xl">
        <div className="flex items-center justify-between mb-5">
          <div>
            <p className="text-xs text-text-subtle">Residência principal</p>
            <p className="text-sm font-medium text-text-primary">São Paulo, SP · 20°C</p>
          </div>
          <span className="inline-flex items-center gap-1.5 text-xs text-success">
            <span className="h-1.5 w-1.5 rounded-full bg-success" />
            12 dispositivos online
          </span>
        </div>

        <div className="grid grid-cols-2 gap-3">
          {heroTiles.map(({ icon: Icon, title, value, sub }, i) => (
            <motion.div
              key={title}
              initial={{ opacity: 0, y: 12 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.4, delay: 0.2 + i * 0.08 }}
              className="rounded-xl bg-bg-elevated border border-border p-4 hover:border-accent/40 transition-colors"
            >
              <div className="flex items-center gap-2 text-text-muted text-xs">
                <Icon size={14} className="text-accent" />
                {title}
              </div>
              <p className="mt-3 display-num text-xl text-text-primary">{value}</p>
              <p className="text-xs text-text-subtle mt-1">{sub}</p>
            </motion.div>
          ))}
        </div>

        <div className="mt-5 rounded-xl bg-bg-elevated border border-border p-4">
          <div className="flex items-center justify-between text-xs text-text-muted">
            <span>Geração de energia · Hoje</span>
            <span className="text-accent">+18%</span>
          </div>
          <Sparkline />
        </div>
      </div>
    </motion.div>
  );
}

function Sparkline() {
  // SVG estático puramente decorativo
  const pts = [
    [0, 28],
    [10, 24],
    [20, 26],
    [30, 18],
    [40, 22],
    [50, 14],
    [60, 16],
    [70, 8],
    [80, 12],
    [90, 6],
    [100, 10],
  ];
  const d = pts.map((p, i) => `${i === 0 ? 'M' : 'L'} ${p[0]} ${p[1]}`).join(' ');
  return (
    <svg viewBox="0 0 100 36" className="mt-3 w-full h-14" preserveAspectRatio="none" aria-hidden>
      <defs>
        <linearGradient id="g" x1="0" x2="0" y1="0" y2="1">
          <stop offset="0%" stopColor="var(--accent)" stopOpacity="0.4" />
          <stop offset="100%" stopColor="var(--accent)" stopOpacity="0" />
        </linearGradient>
      </defs>
      <path d={`${d} L 100 36 L 0 36 Z`} fill="url(#g)" />
      <path d={d} stroke="var(--accent)" strokeWidth="1.5" fill="none" />
    </svg>
  );
}

function FeatureSection() {
  return (
    <section id="recursos" className="border-t border-border bg-bg-primary">
      <div className="mx-auto max-w-6xl px-6 py-20 text-center">
        <h2 className="text-2xl md:text-3xl font-semibold tracking-display text-balance">
          Tudo que você precisa, <span className="text-accent">em um só lugar</span>.
        </h2>
        <p className="mt-4 text-md text-text-muted max-w-2xl mx-auto text-balance">
          Visualize, controle e automatize cada sistema da sua residência inteligente — sem trocar
          de aplicativo.
        </p>

        <div className="mt-12 grid sm:grid-cols-2 lg:grid-cols-4 gap-4 text-left">
          {[
            {
              icon: Sun,
              title: 'Energia solar',
              text: 'Acompanhe geração, autoconsumo e exportação em tempo real.',
            },
            {
              icon: Droplets,
              title: 'Irrigação inteligente',
              text: 'Programe e monitore o consumo de água do seu jardim.',
            },
            {
              icon: Sprout,
              title: 'Qualidade do solo',
              text: 'pH, umidade e nutrientes para cultivar com confiança.',
            },
            {
              icon: Activity,
              title: 'Automações',
              text: 'Crie regras que economizam recursos enquanto você vive.',
            },
          ].map(({ icon: Icon, title, text }) => (
            <div
              key={title}
              className="rounded-xl bg-bg-surface border border-border p-5 hover:border-border-strong transition-colors"
            >
              <span className="inline-flex h-10 w-10 items-center justify-center rounded-lg bg-accent-soft text-accent">
                <Icon size={20} />
              </span>
              <h3 className="mt-4 text-sm font-semibold text-text-primary">{title}</h3>
              <p className="mt-1.5 text-sm text-text-muted">{text}</p>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}

function Footer() {
  return (
    <footer className="border-t border-border bg-bg-primary">
      <div className="mx-auto max-w-6xl px-6 py-10 flex flex-col md:flex-row items-center justify-between gap-4">
        <Logo />
        <p className="text-xs text-text-subtle">
          © {new Date().getFullYear()} NeoEnergy. Feito com energia limpa.
        </p>
        <div className="flex items-center gap-4 text-xs text-text-muted">
          <a href="#" className="hover:text-text-primary">
            Privacidade
          </a>
          <a href="#" className="hover:text-text-primary">
            Termos
          </a>
          <a href="#" className="hover:text-text-primary">
            Contato
          </a>
        </div>
      </div>
    </footer>
  );
}
