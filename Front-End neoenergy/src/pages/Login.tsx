import { useState, type FormEvent } from 'react';
import { Link, useLocation, useNavigate } from 'react-router-dom';
import { Mail, Lock, ArrowLeft } from 'lucide-react';
import { Button } from '@/components/ui/Button';
import { Input } from '@/components/ui/Input';
import { PasswordInput } from '@/components/ui/PasswordInput';
import { Logo } from '@/components/Logo';
import { ThemeToggle } from '@/components/ThemeToggle';
import { useAuth } from '@/hooks/useAuth';
import { AuthVisual } from './_authVisual';

interface LocationState {
  from?: string;
}

export function Login() {
  const navigate = useNavigate();
  const location = useLocation();
  const { login } = useAuth();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState<string | null>(null);

  async function handleSubmit(e: FormEvent) {
    e.preventDefault();
    setError(null);
    setSubmitting(true);
    try {
      await login(email, password);
      const from = (location.state as LocationState | null)?.from ?? '/app/dashboard';
      navigate(from, { replace: true });
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Não foi possível entrar.');
    } finally {
      setSubmitting(false);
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
          <div className="w-full max-w-sm py-12">
            <h1 className="text-2xl font-semibold tracking-display">Bem-vindo de volta!</h1>
            <p className="mt-2 text-sm text-text-muted">
              Acesse sua casa inteligente em segundos.
            </p>

            <form onSubmit={handleSubmit} className="mt-8 flex flex-col gap-4" noValidate>
              <Input
                label="Email"
                type="email"
                autoComplete="email"
                placeholder="voce@neoenergy.com"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                leftIcon={<Mail size={16} />}
                required
              />

              <div>
                <PasswordInput
                  label="Senha"
                  autoComplete="current-password"
                  placeholder="••••••••"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  leftIcon={<Lock size={16} />}
                  required
                />
                <div className="mt-1.5 text-right">
                  <button
                    type="button"
                    className="text-xs text-text-muted hover:text-accent transition-colors"
                  >
                    Esqueceu sua senha?
                  </button>
                </div>
              </div>

              {error ? (
                <p
                  role="alert"
                  className="text-xs text-danger bg-danger/10 border border-danger/20 rounded-md px-3 py-2"
                >
                  {error}
                </p>
              ) : null}

              <Button type="submit" size="lg" fullWidth disabled={submitting}>
                {submitting ? 'Entrando…' : 'Entrar'}
              </Button>
            </form>

            <Divider>ou continue com</Divider>

            <div className="grid grid-cols-3 gap-2">
              <OAuthButton label="Google" />
              <OAuthButton label="Apple" />
              <OAuthButton label="Facebook" />
            </div>

            <p className="mt-8 text-center text-sm text-text-muted">
              Não tem uma conta?{' '}
              <Link to="/cadastro" className="text-accent hover:text-accent-hover font-medium">
                Criar conta
              </Link>
            </p>
          </div>
        </div>
      </div>

      <AuthVisual />
    </div>
  );
}

function Divider({ children }: { children: React.ReactNode }) {
  return (
    <div className="my-6 flex items-center gap-3 text-xs text-text-subtle">
      <div className="flex-1 h-px bg-border" />
      <span>{children}</span>
      <div className="flex-1 h-px bg-border" />
    </div>
  );
}

const oauthIcons: Record<string, JSX.Element> = {
  Google: (
    <svg viewBox="0 0 24 24" width="16" height="16" aria-hidden>
      <path
        fill="#EA4335"
        d="M12 11.5v3h5.2c-.2 1.3-1.7 3.8-5.2 3.8-3.1 0-5.7-2.6-5.7-5.8s2.6-5.8 5.7-5.8c1.8 0 3 .7 3.7 1.4l2.5-2.4C16.6 4.4 14.5 3.5 12 3.5 6.8 3.5 2.5 7.8 2.5 13s4.3 9.5 9.5 9.5c5.5 0 9.1-3.9 9.1-9.3 0-.6-.1-1.1-.2-1.7H12z"
      />
    </svg>
  ),
  Apple: (
    <svg viewBox="0 0 24 24" width="16" height="16" aria-hidden fill="currentColor">
      <path d="M16.4 12.6c0-2.6 2.1-3.9 2.2-4-1.2-1.8-3.1-2-3.7-2-1.6-.2-3.1.9-3.9.9-.8 0-2-.9-3.3-.9-1.7 0-3.3 1-4.2 2.5-1.8 3.1-.5 7.7 1.3 10.2.9 1.2 1.9 2.6 3.3 2.6 1.3-.1 1.8-.9 3.4-.9 1.6 0 2 .9 3.4.9 1.4 0 2.3-1.2 3.2-2.5.7-1 1.3-2.2 1.7-3.4-3.6-1.4-3.4-4.4-3.4-4.4zM13.9 4.2c.7-.9 1.2-2.2 1.1-3.5-1 .1-2.3.7-3.1 1.6-.7.8-1.3 2.1-1.1 3.4 1.2.1 2.4-.6 3.1-1.5z" />
    </svg>
  ),
  Facebook: (
    <svg viewBox="0 0 24 24" width="16" height="16" aria-hidden fill="#1877F2">
      <path d="M22 12a10 10 0 1 0-11.6 9.9v-7H8v-3h2.4V9.8c0-2.4 1.4-3.7 3.5-3.7 1 0 2.1.2 2.1.2v2.3h-1.2c-1.2 0-1.5.7-1.5 1.5V12h2.6l-.4 3h-2.2v7A10 10 0 0 0 22 12z" />
    </svg>
  ),
};

function OAuthButton({ label }: { label: 'Google' | 'Apple' | 'Facebook' }) {
  return (
    <button
      type="button"
      aria-label={`Continuar com ${label}`}
      onClick={() => {
        /* placeholder — sem OAuth real */
      }}
      className="h-11 inline-flex items-center justify-center gap-2 rounded-lg bg-bg-elevated border border-border text-text-primary text-xs hover:border-border-strong hover:bg-bg-surface transition-colors"
    >
      {oauthIcons[label]}
      <span className="hidden sm:inline">{label}</span>
    </button>
  );
}
